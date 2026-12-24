#!/bin/bash
# Runs in the Arch ARM build container: signed packages into the /t volume.
# Never writes to a device.
set -euo pipefail
[ -z "$(ls -A /t)" ] || { echo 'target volume is not empty' >&2; exit 1; }
cp /w/keys/*.gpg /w/keys/*-trusted /w/keys/*-revoked /usr/share/pacman/keyrings/
mapfile -t want </w/packages.txt
sed -i 's/^#\?ParallelDownloads.*/ParallelDownloads = 8/; /^\[options\]/a CacheDir = /pkg' /etc/pacman.conf
pacstrap -C /etc/pacman.conf -c -M /t "${want[@]}" >/w/logs/pacstrap.log 2>&1 || { tail -40 /w/logs/pacstrap.log; exit 1; }
pacman -r /t -Q >/w/logs/packages.txt
pacman -r /t -Dk
grep -nE 'error|failed|warning: .*(conflict|directory permissions)' /w/logs/pacstrap.log | head -40 || true
du -xsh /t
