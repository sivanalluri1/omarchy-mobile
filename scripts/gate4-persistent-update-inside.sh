#!/bin/bash
# Installs a newer device package into the prepared root and fixes its fstab.
set -euo pipefail
pacman -r /p --config /etc/pacman.conf --noconfirm -U /o/omamobile-device-gta4xlveu-"$(cat /pkg/version)"-*.pkg.tar.* 2>&1 | tail -2
sed -i 's/^PARTLABEL=userdata  /LABEL=omamobile-root  /' /p/etc/fstab; cat /p/etc/fstab
