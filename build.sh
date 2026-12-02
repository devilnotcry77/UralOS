#!/bin/bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
[[ $EUID -eq 0 ]] || { echo 'Run sudo ./build.sh'; exit 1; }
[[ $(dpkg --print-architecture) == amd64 ]] || { echo 'amd64 host required'; exit 1; }
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools
mkdir -p work
cd work
if [[ -d config ]]; then lb clean --purge; fi
lb config --mode debian --distribution trixie --architectures amd64 --binary-images iso-hybrid --archive-areas 'main contrib non-free-firmware' --debian-installer live --debian-installer-gui true --apt-recommends true --iso-application 'UralOS 1.0' --iso-volume 'UralOS 1.0' --bootappend-live 'boot=live components locales=ru_RU.UTF-8 keyboard-layouts=us,ru hostname=uralos'
mkdir -p config/package-lists config/hooks/live config/includes.chroot config/archives
cp ../packages.list config/package-lists/uralos.list.chroot
cp -a ../overlay/. config/includes.chroot/
chmod +x config/includes.chroot/usr/local/bin/uralos-*
cp ../configure.hook.chroot config/hooks/live/0900-uralos.hook.chroot
chmod +x config/hooks/live/0900-uralos.hook.chroot
printf '%s\n' 'deb https://deb.debian.org/debian trixie-backports main' > config/archives/backports.list.chroot
cp config/archives/backports.list.chroot config/archives/backports.list.binary
lb build 2>&1 | tee build.log
find . -maxdepth 1 -name '*.iso' -exec sha256sum {} \;
