#!/bin/bash
# Copies the prepared root into a new volume and adds Omarchy's full app list.
set -euo pipefail
if [ -z "$(ls -A /p)" ]; then cp -a /t/. /p/; fi
# Omarchy's setup already wrote two icons that the Yaru package also ships;
# Omarchy's versions are kept, as on a normal install.
I=usr/share/icons/Yaru/scalable/actions; mkdir -p /tmp/icons; cp -a /p/$I/go-{next,previous}-symbolic.svg /tmp/icons/
mapfile -t want < <(cat /w/full-packages.txt; printf '%s\n' hyprland-preview-share-picker omasnap plocate)
sed -i '/^\[options\]/a CacheDir = /pkg' /etc/pacman.conf
pacstrap -C /etc/pacman.conf -c -M /p --needed --overwrite '/usr/share/icons/Yaru/*' "${want[@]}" >/w/logs/persistent-pacstrap.log 2>&1 || { tail -30 /w/logs/persistent-pacstrap.log; exit 1; }
cp -a /tmp/icons/. /p/$I/
pacman -r /p -Dk; pacman -r /p -Q >/w/logs/persistent-packages.txt; wc -l </w/logs/persistent-packages.txt
pacman -r /p -Q mesa aquamarine hyprland omarchy chromium
grep -nE '^error|failed|\.pacnew|\.pacsave' /w/logs/persistent-pacstrap.log | head -20 || true
du -xsh /p
