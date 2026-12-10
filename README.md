# weavesim platform: releases

Release notes, the launcher, and the update manifest for the platform. The only image published is the small installer, `ghcr.io/weavesim/weavesim-installer`; the platform's own image is built on your machine from the release's files.

> **Status:** [0.9.0](https://github.com/weavesim/weavesim-release/releases/tag/v0.9.0) is out (`weavesim update --yes` from 0.8.0). It changes some project file formats and does not migrate old ones: read the release notes before you update. It is an early release: only Linux with Docker and Podman have been tried. Releases from the old releases repository do not update to it: install it fresh.

## Install

You need Docker or Podman. Then, in a terminal:

```
mkdir -p ~/bin
curl -fsSL https://raw.githubusercontent.com/weavesim/weavesim-release/main/launcher/weavesim -o ~/bin/weavesim
chmod +x ~/bin/weavesim
~/bin/weavesim update
~/bin/weavesim up
```

With **Podman**, start its socket once first: `systemctl --user enable --now podman.socket` (details for Docker and Podman: [docs/install.md](docs/install.md#docker-or-podman)). The first `update` builds the platform on your machine and takes a few minutes. `up` prints the address to open in your browser. The full guide, with updating, mirrors and checking a release by hand: [docs/install.md](docs/install.md). You do not need to download any of the release files by hand.

## What is here

- `CHANGELOG.md`: the release notes.
- `LICENSE`: MIT, for the files in this repository (the launcher, the Compose files and the guides).
- `LICENSE-RELEASES.txt`: the end-user licence for what is downloaded or built from a release (the release files and the images, including the installer image). The MIT licence does not cover them. The platform is free to use under it.
- `launcher/`: the `weavesim` script that starts, stops and updates the platform (Linux and macOS; Windows has no installer commands yet).
- `cosign.pub`: the public keys that sign each release's manifest and `SHA256SUMS`.
- `docs/`: install (with update, mirrors and verifying a release) and migrate guides.
- GitHub Releases: the release's files, `latest.json` and `SHA256SUMS` with their signatures.

## Reporting a problem

- **Bugs:** open an issue and fill in the form. Include the output of `weavesim --version`. **Do not attach confidential models, project files, keys or tokens.**
- **Security problems:** use the private reporting link on the Security tab. Do not open a public issue.
- **Anything that cannot be public:** write to **weavesim@umitas.com**.
