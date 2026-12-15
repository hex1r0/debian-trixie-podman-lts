# Podman 5.8.x for Debian Trixie

The Actions workflow checks daily for stable upstream 5.8.x releases and can also run manually. It builds native amd64 and arm64 packages against Debian 13, installs each in a fresh Trixie environment and tests rootless container execution before publishing both packages and SHA256SUMS together.

Download the package matching `dpkg --print-architecture` and SHA256SUMS from the same GitHub Release, then run these commands in the download directory.

```sh
sha256sum --check --ignore-missing SHA256SUMS
sudo apt install ./podman_*_"$(dpkg --print-architecture)".deb
podman --version
```

The package upgrades Debian's podman package in place. Runtime helpers come from Trixie. Releases use a Debian packaging revision independent of the upstream version. Increment packaging/revision when publishing a packaging change for an already published version.
