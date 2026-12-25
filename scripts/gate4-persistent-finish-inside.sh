#!/bin/bash
# Turns /p into the installable root: kernel 7 modules, device package, clean
# first-boot state. Run gate4-persistent-firstboot after it.
set -euo pipefail
P=/p; KR=7.3.3-gta4xlve
rm -f $P/etc/systemd/system/p613-*.service $P/etc/systemd/system/*.wants/p613-*.service $P/etc/systemd/network/10-p613-usb.network $P/etc/modules-load.d/p613.conf $P/.p613-finished
rm -rf $P/usr/lib/p613 $P/usr/lib/modules
mkdir -p /m && tar -xf /k/modules.tar -C /m && mkdir -p $P/usr/lib/modules && cp -a --no-preserve=ownership /m/lib/modules/$KR $P/usr/lib/modules/
depmod -b $P -a $KR
# The RAM trial copied this file over the packaged one
pacman -r $P --config /etc/pacman.conf --noconfirm -U --overwrite 'usr/share/alsa/ucm2/Samsung/*' /o/*.pkg.tar.* >/w/logs/device-package.log 2>&1 || { tail -20 /w/logs/device-package.log; exit 1; }
sed 's/@OMARCHY_CHANNEL@/stable/' /src/rootfs/pacman.conf >$P/etc/pacman.conf
install -m644 /src/packages/omamobile-device-r8q/omamobile-mirrorlist $P/etc/pacman.d/omamobile-mirrorlist
rm -f $P/var/lib/pacman/sync/*
printf '# The root must stay on userdata; no other internal partition is mounted.\nLABEL=omamobile-root  /  ext4  rw,relatime  0 1\n' >$P/etc/fstab
chroot $P userdel -r tablet 2>/dev/null || true
rm -rf $P/home/tablet $P/var/lib/omamobile/firstboot $P/var/log/omamobile $P/var/log/omarchy-install.log $P/root/.ssh $P/etc/NetworkManager/system-connections/*
install -Dm600 /firstboot.conf $P/etc/omamobile/firstboot.conf
systemctl --root=$P enable tqftpserv rmtfs omamobile-gta4xlveu-usb omamobile-gta4xlveu-usb-keepalive omamobile-gta4xlveu-storage-guard omamobile-gta4xlveu-boot-ok >/dev/null 2>&1
grep -E '^(tablet|alarm):' $P/etc/passwd || echo 'no user yet'
pacman -r $P --config /etc/pacman.conf -Q | wc -l
