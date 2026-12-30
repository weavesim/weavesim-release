# Install, run, update, back up and remove the platform (Linux)

The platform comes as two container images. You need Docker or Podman and nothing else.

| Image | What it is | Size |
|---|---|---|
| `weavesim` | Modelica: the page, the API, the MCP server for agents, the WebAssembly engine and the native engine for long runs and sweeps | 288 MB |
| `weavesim-tools` | `weavesim` plus the Rumoca code generator, the C, Arm and WebAssembly compilers, QEMU, matiec, OpenPLC and Beremiz, for generating and validating controller code | 2.9 GB |

Run one or the other, never both: they use the same port and the same projects folder, so a project moves between them with no conversion. Start with `weavesim`; use `weavesim-tools` when a job tells you it needs it (`needs-tools-image`).

Nothing is sent anywhere unless you set a model server for the assistant, or turn on the check for new releases (below). There is no telemetry. The check is off until you say yes.

## Install

**Status:** 0.6.0 is out: the first release from [`weavesim/weavesim-release`](https://github.com/weavesim/weavesim-release). An install of an earlier release (from the old releases repository) does not update to it: install 0.6.0 fresh, and start new projects (projects of 0.5.0 or earlier are not supported). It is an early release: only Linux with Docker has been tried (see the end of this page). To install, follow the steps below.

The platform is installed by a small program, the **installer**, that runs in a container of its own. It downloads the release's files, checks each one against the release's signed manifest, builds the image **on your machine** (so the first install takes a few minutes and needs internet: the base image and the Ubuntu packages come from their own sources), and starts it. Nothing is built from files that do not match the signature.

1. Install Docker (https://docs.docker.com/get-docker/) or Podman.
2. Copy `launcher/weavesim` to a folder on your PATH, for example `~/bin/weavesim`, and make it executable: `chmod +x ~/bin/weavesim`.

### Docker or Podman

The launcher uses `docker` when it finds it, and otherwise `podman`. A `docker` command that is really Podman (the `podman-docker` package installs one) is recognised and treated as Podman. Both are fine; the steps differ a little.

**Podman** (tried rootless, on a Linux server). `weavesim update` builds the image through Podman's API, which listens on a socket that rootless Podman does not start by itself. Start it once:

```
systemctl --user enable --now podman.socket
```

Check it with `systemctl --user is-active podman.socket` (it prints `active`). `enable --now` keeps it on after you log in again; `start` instead of `enable --now` runs it for this session only. On a server nobody logs into, also run `loginctl enable-linger $USER`, or the socket and the daily update timer stop when you log out. Podman's `--init` needs the small `catatonit` program, which is normally installed with Podman; if `weavesim up` complains that it is missing, install it (`sudo apt install catatonit`). The launcher gives Podman the options it needs (`--userns=keep-id`, `--security-opt label=disable` for SELinux, a health check, and a scratch folder that Podman can open to your user), so you do not.

**Docker.** The launcher looks for the engine's socket in these places, in this order, and uses the first that exists: `WEAVESIM_ENGINE_SOCKET`, `DOCKER_HOST` (when it is a `unix://` address), `/var/run/docker.sock`, the active Docker context, rootless Docker's (`$XDG_RUNTIME_DIR/docker.sock`), Docker Desktop's (`~/.docker/run/docker.sock`, `~/.docker/desktop/docker.sock`) and Colima's (`~/.colima/default/docker.sock`). If yours is elsewhere, find it with `docker context inspect --format '{{.Endpoints.docker.Host}}'` and name it: `WEAVESIM_ENGINE_SOCKET=/path/to/socket weavesim update`. When it finds none, it prints where it looked.

**The launcher is a file of its own.** `weavesim update` updates the platform, not the launcher (after the update that brings signing in, get the new one: the old one cannot print the key). To get a newer launcher, run the three download lines of step 2 again. Use the same `--volume` (or `WEAVESIM_VOLUME`) for every command: `update`, `check` and `rollback` look for the installation in that folder.

## Start

```
weavesim up
```

`weavesim` always needs a command: on its own it prints the list of commands and options and starts nothing, so nothing happens by default (no container, no folder made).

It prints a link, `http://127.0.0.1:9091/#key=…`, and where your projects are (`~/weavesim-projects`; choose another folder with `--volume DIR`, another port with `--port N`). Open the link in a browser: it signs that browser in, once. `weavesim url` prints the link again. The first time, a card says where the folder is, whether the assistant has a model, and offers Test connection; Dismiss hides it.

The container runs as you, with a read-only root and no added privileges, and the port is published on this machine only. See [Signing in, and other machines](#signing-in-and-other-machines).

`weavesim --view-port N up` also serves share links (read-only dashboards, Run view and dashboard (in the guide inside weavesim)) on port N of this machine, and nothing else on that port. `--view-host 0.0.0.0` publishes it to other machines, with no encryption: put a TLS proxy in front of it before you use it outside a trusted network. `WEAVESIM_VIEW_PORT` and `WEAVESIM_VIEW_HOST` are the same settings in the environment.

With Docker Compose instead: copy `launcher/compose.yaml` next to a folder `projects`, then `WEAVESIM_UID=$(id -u) WEAVESIM_GID=$(id -g) docker compose up`. Add `--profile tools` for `weavesim-tools` (stop the other first), or `--profile local-model` for a model server of your own (Ollama; you download the model and its licence is yours).

## Your projects, and after a restart

Your projects are plain folders in the projects folder (`~/weavesim-projects`), not in the container. The container can be stopped, removed, replaced by a new release or restarted by the machine, and the folder is untouched. Make a project from the page (the project menu: new, from a template, or Open ZIP), have an agent make one through the MCP server, or put a folder with a `platform.toml` into the projects folder yourself with any editor; the page lists it. The examples in the page are read only: copy one to make your own. Every change made through the page or the API is saved at once as one step of the project's history, and Undo takes it back. If you change a file in the folder while the page is open, the page does not notice by itself: reload the project to see it. If the page then saves its older text, the save is refused (nothing of your edit is overwritten) and the page asks you to reload.

`weavesim up` starts the container with a restart policy (`unless-stopped`): after a crash, or when the machine restarts, Docker starts it again by itself, with the same folder, until you run `weavesim stop`. This needs Docker itself to start with the machine: on Linux `sudo systemctl enable docker` (the default on most systems); with Docker Desktop, turn on "Start Docker Desktop when you sign in". With Podman the restart policy is not enough: run the container from a systemd user unit (`podman generate systemd --new --name platform`), which is not yet tested here. With Docker Compose the same policy is in `compose.yaml`.

## Signing in, and other machines

The projects folder has an **access key**. Whoever shows it has full control over your projects, so treat the link like a password. A browser is asked for it once; `weavesim key new` makes another one and signs every browser out. There is no way to switch signing in off.

**From another machine of your network:** `weavesim --open up`, then open the link with this machine's name or address in place of `127.0.0.1`. The door then speaks **TLS only**, also for your own browser: the server makes a certificate of its own, so the browser warns once (compare the fingerprint in `weavesim logs`). To use your own certificate, run the program with `--network --tls-cert <file> --tls-key <file>`. With Docker Compose, which cannot know the machine's names, give them for the certificate: `WEAVESIM_BIND=0.0.0.0 WEAVESIM_TLS_NAMES=desk.lan,192.168.1.20 docker compose up`.

**An agent client on another machine:** With `--open` the server speaks https with a certificate of its own, so the client has to be given it. Copy `.platform/door/tls/cert.pem` from the projects folder to the client's machine and point the client at it (for Claude Code and other Node programs: `NODE_EXTRA_CA_CERTS=/path/to/cert.pem`), then use `https://<the server's name or address>:9091/mcp/<project>`. The certificate names the server's own name and addresses.

**Revoking:** `weavesim key new` ends every session at once: browsers, open pages and programs that hold a session.

**Windows with the server in WSL:** `http://localhost:9091` from the Windows browser needs none of this; use the link as it is.

## Work on a server

To work on a platform that runs on another machine (a server, a lab PC) as if it were local, without publishing it to the network, open an SSH tunnel to it. `connect` prints the link that signs you in: it asks that machine for its access key over the SSH connection (if it cannot, run `weavesim key` there).

```
weavesim connect myserver        # myserver: a name ssh knows (~/.ssh/config), or user@machine
weavesim disconnect myserver     # close it; with no name, every tunnel
```

`connect` prints an address such as `http://127.0.0.1:9091`: open it and the page, the projects and the assistant are those of the server. The projects are on the server, not on this machine. What it needs:

- **On the server:** the platform running (`weavesim up`, or `docker compose up`), listening on its own `127.0.0.1:9091`. If it uses another port, `weavesim connect myserver --remote-port N`.
- **On this machine:** `ssh` and the `weavesim` file, nothing else (no Docker, no local platform). If a platform runs here on port 9091 too, `connect` uses the next free port and prints it; `--port N` names one.
- **Sign-in:** the one ssh already does, with your own keys, ssh-agent and `~/.ssh/config` (ProxyJump and the rest), exactly as for `ssh myserver`. A private key works, and where the server allows it a password does too: ssh asks on the terminal, for the password, the passphrase of a key, or whether to trust a server it has not met. The answers go to ssh itself, never through the launcher, which keeps and logs nothing; the launcher never trusts a new host key by itself. There is no new password, token or certificate, and the traffic is encrypted by ssh.
- **Without questions:** `weavesim connect myserver --no-ask` (or `WEAVESIM_CONNECT_ASK=0`) runs ssh in batch mode: it asks nothing and fails instead, which is what a script needs. Then the key must work on its own: a passphrase key loaded into ssh-agent (`ssh-add`), and a new server accepted once with `ssh myserver`.

The tunnel listens on `127.0.0.1` of this machine only. It stays open until `weavesim disconnect`, or ends by itself after about 90 seconds without a network. `weavesim.cmd` (Windows) has no `connect` yet: use `ssh -N -L 9091:127.0.0.1:9091 myserver`, or run `platform` in WSL.

This is not the `--remote` door of the live data: that one gives other machines the live data routes only, with tokens, and no project work.

## The assistant

The assistant needs a model server that speaks the OpenAI request (Ollama, vLLM, llama.cpp, LM Studio, or the OpenAI API). Open the assistant, then Settings, and give the server's address and the model's name; the key, if any, is kept on the server and is never shown again. Without a model everything else works. To use your own Claude Code instead, `weavesim --claude up` mounts your `claude` program (read-only) and your sign-in folder `~/.claude` (read-write) into the container; that lets anything in the container read your sign-in, so it is off unless you ask for it.

## Agent clients (MCP)

An agent client (Claude Code, Cursor, any program that speaks the [Model Context Protocol](https://modelcontextprotocol.io)) can read and change a project through the same tools the assistant uses: every change is a step of the project's history, named `assistant`, which Undo takes back. There are two ways to connect; the first needs only what is installed above.

**1. Through the launcher (standard input and output).** The client starts the program itself, in a container of its own with no network, over your projects folder.

```
weavesim mcp-config
```

prints the client's configuration: `"command"` is `docker` (or `podman`) and `"args"` run the `weavesim` image with `mcp`, the root read-only, all capabilities dropped, your user, and the projects folder mounted as `/workspace`. Put it in the client's file (for Claude Code, `.mcp.json` of the folder you work in, or `claude mcp add-json weavesim '<the object under "weavesim">'`). The image must be on the machine: run `weavesim up` once.

No project is named in it. **The client chooses the project while it works**: it calls `list_projects`, then `use_project` with a name, and every other tool works on that project until it chooses another. On a new setup the folder has no projects yet: the client makes one with `create_project` (a template, a copy or a ZIP), then chooses it. To let the client read and not write, add `"--mode", "read-only"` after `"mcp"` in `args`.

This process is not the server of the page (it has no network, so it cannot reach it): the page does not follow its changes as they happen; reload the project to see them.

**2. Through the running server (HTTP).** The server that serves the page also answers at `/mcp/<project>`, so a client connects to it with no second process and the page follows every change. The project is named in the address, one connection for each. A client sends the access key as its bearer (it stays the same when the server restarts):

```
claude mcp add --transport http weavesim http://127.0.0.1:9091/mcp/my_chiller \
  --header "Authorization: Bearer $(weavesim key)"
```

A client on another machine reaches `/mcp` of a server started for other machines (`weavesim --open up`, see [Signing in, and other machines](#signing-in-and-other-machines)), or through [an SSH tunnel](#reaching-it-from-another-machine) (`weavesim connect`), or run the first way on the machine of the server. The `--remote` door of the live data does not open `/mcp`. The tools, and where to see what a client did, are in For people who build (in the guide inside weavesim).

## Update

```
weavesim check             is there a newer release, and what would it ask?
weavesim update            install the newest release
weavesim rollback          go back to the release before
```

`weavesim update` runs the installer, which, in this order: reads the signed manifest and refuses it if its signature is not one of the keys built into the program; downloads the files and refuses any that does not match the manifest; **builds the new image beside the running one** (nothing changes until it is built); copies `.platform` (settings, sessions, secrets) to `.platform/backups/`; stops the running container and starts a new one with **the same settings** (the read-only root, the port, the volume, your `--claude` or `--view-port`); waits until it is healthy; and **puts the old one back** (and `.platform`) if it is not. The old release stays as the image `weavesim:previous`, which is what `weavesim rollback` starts.

**Your projects are never changed by an update.**

A release that changes an interface or brings new tools is not installed until you say yes (`--yes`); a release that is too old to update to directly is refused (update in steps, as its notes say). Other options: `--patch-only`, `--to X.Y.Z`, `--no-snapshot`, `--check` (the same as `weavesim check`), and `--tools` for the weavesim-tools image.

### Hearing about a new release

The check is **off until you turn it on**. The first-run card asks once. When it is on, once a day the server reads two small files from the release site (a manifest and its signature): no cookie, no identifier, nothing about you or your projects. A notice then shows on the page, with what the release asks of you and a link to its notes. `WEAVESIM_UPDATE_CHECK=0` (or `--no-update-check` on the server) turns it off for good. `weavesim check` asks once, when you run it, whatever the setting.

### Updating by itself

```
weavesim update --install-timer     every day, by itself
weavesim update --remove-timer
```

This installs a systemd user timer (on macOS a launchd agent) that runs `weavesim --auto update` every day. **It installs only a patch release of the one you have, or a security release, and only one that changes no interface, needs no migration and brings no new tools.** Everything else is shown by the page and by `weavesim check` and waits for you. It **never interrupts your work**: before it switches it asks the running platform whether it is busy (a job running, a tool call, a change being written), waits up to six hours (`--max-wait`), and otherwise leaves the switch to the next night. The log is `.platform/update-timer.log` in your projects folder. A systemd user timer runs while you are logged in; on a server nobody logs into, run once `loginctl enable-linger <your user>`.

### Behind a firewall, or from a mirror

A site that cannot reach the release site can mirror it. Copy the manifest files (`stable/latest.json`, `stable/latest.json.sig`, and `versions/` if you use `--to`) to a web server of your own and set `WEAVESIM_MANIFEST_URL=https://mirror.example/releases`; copy the release files to one folder and set `WEAVESIM_FILES_URL=https://mirror.example/releases/files` (each file is then fetched from there, by its name). The manifest is **signed** and holds each file's SHA-256, so a mirror cannot change a release: it can only serve it, and a changed manifest or file is refused. The base image and the packages are fetched by the engine from Docker Hub and Ubuntu's mirrors; to use your own, configure the engine (a registry mirror, an apt proxy) as you would for any build. `WEAVESIM_INSTALLER_IMAGE` names another installer image, `WEAVESIM_ENGINE_SOCKET` the engine's socket (Podman: `systemctl --user start podman.socket`, and the launcher finds `$XDG_RUNTIME_DIR/podman/podman.sock`).

### Checking a release by hand

Each release has `SHA256SUMS` and a signature of it, and the manifest has a signature too (`latest.json.sig`). The public keys are in the program and in the release repository (`cosign.pub`). With `cosign` installed:

```
cosign verify-blob --key cosign.pub --signature latest.json.sig --insecure-ignore-tlog=true latest.json
cosign verify-blob --key cosign.pub --signature SHA256SUMS.sig --insecure-ignore-tlog=true SHA256SUMS
sha256sum -c SHA256SUMS
```

The images you build are not signed: what is signed are the files they are built from, and the installer checks those before it builds. The scan and the SBOM published with a release describe the image that the release's maintainers built from the same files at release time; yours may have newer Ubuntu packages, because it is built on your machine against the current ones (`weavesim update` after a new toolchain release, or when you want fresh packages).

### If an update fails

| What you see | What it means | What to do |
|---|---|---|
| `does not match the signed manifest` | a downloaded file is not the one that was signed | nothing was changed; try again, or check your mirror |
| `does not match any key of this build` | the manifest is not signed by a key this program trusts | nothing was changed; do not use that release site |
| `this update needs your yes` | the release changes an interface or brings new tools | read its notes, then `weavesim update --yes` |
| `the build failed, so nothing was changed` | a step of the build failed (a mirror down, no disk) | the running platform is untouched; try again |
| `the old container was put back and is running again` | the new one was not healthy | nothing is lost; report the message with `weavesim logs` |

## Back up and restore

Your projects, the assistant's settings, its sessions and the secrets file are plain files in the projects folder. Copy the folder to back it up, and copy it back to restore. The secrets file holds the model server's key (mode 600), so a backup holds the key too.

## Stop and remove

`weavesim stop` removes the container and leaves your projects folder. To remove the platform completely: `weavesim stop`, then `docker rmi platform weavesim-tools`, then delete the folder if you no longer want your projects.

## If something goes wrong

| What you see | What to do |
|---|---|
| `platform: Docker or Podman is needed` | Install one of them. |
| `platform: no socket of the container engine was found. Looked at: …` | Podman: `systemctl --user enable --now podman.socket`, then try again. Docker: find the socket with `docker context inspect --format '{{.Endpoints.docker.Host}}'` and name it with `WEAVESIM_ENGINE_SOCKET=/path`. |
| `the container engine's socket is not at …` | The path you gave in `WEAVESIM_ENGINE_SOCKET` does not exist: correct it, or unset the variable to let the launcher look. |
| `unknown mount option "uid=…"`, or `DOCKER_HOST: parameter not set` | An older launcher: download the launcher again (step 2). |
| `weavesim up` complains about a missing init program or `catatonit` (Podman) | `sudo apt install catatonit`. |
| `platform: port 9091 is already in use on this machine` | Something else holds the port: start on another one, `weavesim --port 9092 up`, or find what holds it with `ss -ltnp \| grep :9091`. `check`, `update` and `rollback` find the container wherever it runs. |
| It did not become healthy | `weavesim logs`. |
| A job says `needs-tools-image` | Run `weavesim stop`, then `weavesim --tools up`. |
| The folder is not yours or not writable | The launcher runs the container as your user: make the folder yours (`chown -R $(id -u) DIR`). |
| The assistant says it has no model | Settings, then the model's address and name; Test connection. |

## What is tested

Linux (x86-64) with Docker is tested. Podman has been tried by hand, rootless on one Linux server: `update`, `up` and `check`, and installing and removing the daily timer. macOS and Windows (`weavesim.cmd`) are written but not yet tested; on Windows, the way to run it is inside WSL 2 (a Linux environment, with Docker), which is not tested either; arm64 images are not built yet.
