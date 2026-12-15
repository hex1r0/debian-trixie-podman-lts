# Podman 5.8.x LTS for Debian 13 (Trixie)

This repository packages Podman for `amd64` and `arm64`. Installing it upgrades Debian’s existing `podman` package in place.

## Install with APT

Run this once on each Trixie host. The `.sources` file includes the repository’s public signing key.

```sh
curl -fsSL https://github.com/hex1r0/debian-trixie-podman-lts/releases/download/apt-trixie/podman-lts.sources -o podman-lts.sources &&
  sudo install -m 0644 podman-lts.sources /etc/apt/sources.list.d/podman-lts.sources &&
  sudo apt update &&
  sudo apt install podman &&
  podman --version
```

Future 5.8.x updates arrive through your usual `sudo apt update && sudo apt upgrade`. If the download returns **404**, use a release package below until the maintainer publishes the APT repository.

## Install a single release

Check your architecture with `dpkg --print-architecture`. From the same [versioned release](https://github.com/hex1r0/debian-trixie-podman-lts/releases/latest), download the matching `.deb` and `SHA256SUMS` into an empty directory. Run these commands there.

```sh
sha256sum --check --ignore-missing SHA256SUMS &&
  sudo apt install ./podman_*_"$(dpkg --print-architecture)".deb &&
  podman --version
```

## Maintainer setup

To publish the APT repository for the first time, run this on a machine with GnuPG and GitHub CLI. Sign in to `gh` with an account that can set repository secrets and run workflows.

```bash
set -o pipefail
repo=hex1r0/debian-trixie-podman-lts
key='Podman LTS APT archive <podman-lts@users.noreply.github.com>'

gpg --batch --pinentry-mode loopback --passphrase '' \
  --quick-generate-key "$key" rsa3072 sign 0 &&
  gpg --armor --export-secret-keys "$key" | gh secret set APT_SIGNING_KEY --repo "$repo" &&
  gh workflow run apt.yml --repo "$repo"
```

Keep a secure backup of this key. Once the [APT workflow](https://github.com/hex1r0/debian-trixie-podman-lts/actions/workflows/apt.yml) succeeds, the install command above is ready to use.

The [build workflow](https://github.com/hex1r0/debian-trixie-podman-lts/actions/workflows/release.yml) checks daily for new upstream 5.8.x releases. It installs each package on clean Trixie and runs a rootless container on both architectures before publishing. The APT workflow then updates the signed index. To publish a packaging fix for the same upstream version, increment [packaging/revision](packaging/revision).
