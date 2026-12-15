#!/usr/bin/env bash
# Run inside the Trixie build container from the packaging checkout.
set -euo pipefail
: "${TAG:?}" "${COMMIT:?}"
[[ $TAG =~ ^v5\.8\.[0-9]+$ && $COMMIT =~ ^[a-f0-9]{40}$ ]]
repo=$PWD
version="${TAG#v}-$(cat packaging/revision)~deb13u1"
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends build-essential git pkg-config \
  libapparmor-dev libbtrfs-dev libgpgme-dev libseccomp-dev libsqlite3-dev \
  libsystemd-dev libsubid-dev go-md2man man-db python3
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work"
git init -q
git fetch -q --depth=1 https://github.com/podman-container-tools/podman.git "refs/tags/$TAG:refs/tags/$TAG"
git checkout -q --detach "$TAG"
[[ $(git rev-parse HEAD) == "$COMMIT" ]]
root=$work/debian/podman
export GOMD2MAN=/usr/bin/go-md2man PREFIX=/usr GOFLAGS='-trimpath -mod=vendor' GOTOOLCHAIN=auto
make podman rootlessport quadlet docs
make DESTDIR="$root" install.bin install.systemd install.man
install -Dm644 completions/bash/podman "$root/usr/share/bash-completion/completions/podman"
install -Dm644 LICENSE "$root/usr/share/doc/podman/copyright"
install -Dm644 "$repo/packaging/control" debian/control
printf 'podman (%s) trixie; urgency=medium\n\n  * Build upstream %s.\n\n -- hex1r0 <1162240+hex1r0@users.noreply.github.com>  %s\n' \
  "$version" "$TAG" "$(date -R)" > debian/changelog
gzip -9cn debian/changelog > "$root/usr/share/doc/podman/changelog.Debian.gz"
mkdir -p "$root/DEBIAN" "$repo/dist"
strip "$root/usr/bin/podman" "$root"/usr/libexec/podman/{quadlet,rootlessport}
dpkg-shlibdeps "$root/usr/bin/podman" "$root"/usr/libexec/podman/{quadlet,rootlessport}
dpkg-gencontrol -ppodman -P"$root"
dpkg-deb --root-owner-group --build "$root" "$repo/dist/"
