#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y /dist/*.deb busybox-static
[[ $(podman --version) == "podman version ${TAG#v}" ]]
useradd --create-home --shell /bin/bash smoke
runtime=$(mktemp -d)
chown smoke:smoke "$runtime"
mkdir -p /tmp/rootfs/bin
cp /bin/busybox /tmp/rootfs/bin/
tar -C /tmp/rootfs -cf /tmp/rootfs.tar .
runuser -u smoke -- env HOME=/home/smoke XDG_RUNTIME_DIR="$runtime" bash -eu <<'TEST'
args=(--storage-driver=vfs --cgroup-manager=cgroupfs --events-backend=file)
podman "${args[@]}" import /tmp/rootfs.tar localhost/smoke
[[ $(podman "${args[@]}" run --rm --cgroups=disabled --network=none localhost/smoke /bin/busybox echo ready) == ready ]]
TEST
