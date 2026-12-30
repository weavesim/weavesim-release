# weavesim

A workbench for modelling and simulating systems, on your own machine. The systems are often physical (a tank, a chiller, a battery charger, a solar pump), but anything that produces numbers over time works: sensors, databases, a weather service, a feed of ships. So does anything in which things happen at moments: a queue, a repair crew, payments on a network, a cluster of servers. You use it from a browser, from a built-in assistant, or from a terminal agent over MCP. Everything you make is a plain file in a folder.

```
  models ---------+
  (Modelica, C,   |
   events)        |
                  +--> scenario --> run --> dashboard
  inputs ---------+     (what is      |     (charts, diagram,
  (replayed data,        wired to     |      3-D views, maps)
   live values)          what)        |
                                      +--> compare with a recording,
                                           fit the settings to it

  device or service --> source file --> live values --> shadow
  (Modbus, MQTT, OPC UA,                 with their      the model runs beside the real
   web services, files, ...)             quality         thing, read only, and raises an
                                                         alarm when they drift apart
```

- Describe parts of a system as models, put them in a scenario, run it and look at the results.
- Model things that happen at moments, in tables or on a network, with a short script; see every event, what it changed and why another was refused.
- Let a study run a scenario many times to find the best choice within your limits, and test it on data it was not chosen on. Forecast what is likely to come, and run a scenario on that.
- Show it: networks, events played one after the other, runs side by side, charts, maps and 3-D views, and a story that explains a run step by step, on a link you can share.
- Compare the simulation with a recording of the real system, and fit its settings to it.
- Run the model beside live data (Modbus, MQTT, OPC UA, web services, Postgres) and get an alarm when they drift apart.
- Ask the built-in assistant to build and check things, or let a terminal agent work on your projects.
- Let workflows and rules run by themselves, and generate controller code from a model.

**[A five-minute tour](docs/tour.md)** · [Install](docs/install.md) · [Release notes](CHANGELOG.md)

> **Status:** [0.11.0](https://github.com/weavesim/weavesim-release/releases/tag/v0.11.0) is out. It changes things that older releases did: read the release notes before you update, and update with `weavesim update --yes`. It is an early release: only Linux on x86-64 has been tried, with Docker, and by hand with Podman. There are no arm64 images yet.

This repository holds the release notes, the launcher, and the update manifest. The only image published is the small installer, `ghcr.io/weavesim/weavesim-installer`; the platform's own image is built on your machine from the release's files.

## Install

You need a Linux machine with an x86-64 processor, with Docker or Podman. On Windows, run it inside WSL 2, which is Linux (not tried yet). Then, in a terminal:

```
mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/weavesim/weavesim-release/main/launcher/weavesim -o ~/bin/weavesim
chmod +x ~/bin/weavesim
~/bin/weavesim update
~/bin/weavesim up
```

With **Podman**, start its socket once first: `systemctl --user enable --now podman.socket` (details for Docker and Podman: [docs/install.md](docs/install.md#docker-or-podman)). The first `update` builds the platform on your machine and takes a few minutes. `up` prints the address to open in your browser. The full guide, with updating, mirrors and checking a release by hand: [docs/install.md](docs/install.md). You do not need to download any of the release files by hand. The full user guide, with pictures and worked examples, is inside the product behind the **?** button.

## What is here

- `CHANGELOG.md`: the release notes.
- `LICENSE`: MIT, for the files in this repository (the launcher, the Compose files and the guides).
- `LICENSE-RELEASES.txt`: the end-user licence for what is downloaded or built from a release (the release files and the images, including the installer image). The MIT licence does not cover them. The platform is free to use under it.
- `launcher/`: the `weavesim` script that starts, stops and updates the platform (written for Linux and macOS, tested on Linux x86-64 only; on Windows, use it inside WSL 2).
- `cosign.pub`: the public keys that sign each release's manifest and `SHA256SUMS`.
- `docs/`: the tour, and the install guide (with update, mirrors and verifying a release).
- GitHub Releases: the release's files, `latest.json` and `SHA256SUMS` with their signatures.

## Reporting a problem

- **Bugs:** open an issue and fill in the form. Include the output of `weavesim --version`. **Do not attach confidential models, project files, keys or tokens.**
- **Security problems:** use the private reporting link on the Security tab. Do not open a public issue.
- **Anything that cannot be public:** write to **weavesim@umitas.com**.
