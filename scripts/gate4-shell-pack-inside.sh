#!/bin/bash
# Tablet settings and storage guard for the prepared root, then a squashfs for
# RAM. Only copies are trimmed; the /t volume keeps every file.
set -euo pipefail
T=/t; H=$T/home/tablet
systemctl --root=$T enable sddm.service >/dev/null 2>&1
sed -i 's/^local omarchy_monitor_scale = .*/local omarchy_monitor_scale = 1.6/; s/^local omarchy_gdk_scale = .*/local omarchy_gdk_scale = 1/' $H/.config/hypr/monitors.lua
grep -E '^local' $H/.config/hypr/monitors.lua
install -Dm755 /g/storage-guard $T/usr/lib/p613/storage-guard
install -Dm644 /dev/stdin $T/etc/systemd/system/p613-storage-guard.service <<'N'
[Unit]
Description=Keep every internal block device read-only (RAM trial)
DefaultDependencies=no
After=systemd-udevd.service
Before=sysinit.target rmtfs.service
FailureAction=reboot-force
RebootArgument=recovery
[Service]
Type=exec
ExecStart=/usr/lib/p613/storage-guard watch
[Install]
WantedBy=sysinit.target
N
install -Dm755 /w/deadline $T/usr/lib/p613/deadline
install -Dm644 /dev/stdin $T/etc/systemd/system/p613-deadline.service <<'N'
[Unit]
Description=Return to recovery after 15 minutes (RAM trial only)
DefaultDependencies=no
Before=sysinit.target
FailureAction=reboot-force
RebootArgument=recovery
[Service]
Type=forking
ExecStart=/usr/lib/p613/deadline 900
[Install]
WantedBy=sysinit.target
N
install -m644 /ucm/HiFi.conf $T/usr/share/alsa/ucm2/Samsung/gta4xlve/HiFi.conf
systemctl --root=$T enable p613-deadline.service p613-storage-guard.service >/dev/null 2>&1
chroot $T ufw allow in on usb0 to any port 67 proto udp >/dev/null 2>&1 || true  # saved; there is no live firewall here
grep -q 'usb0 -p udp --dport 67 -j ACCEPT' $T/etc/ufw/user.rules
rm -f /w/shell.squashfs
mksquashfs $T /w/shell.squashfs -comp gzip -b 256K -noappend -no-progress -wildcards -e \
  'usr/include' 'usr/share/doc/*' 'usr/share/man/*' 'usr/share/gir-1.0' 'usr/share/info/*' 'usr/share/gtk-doc/*' \
  'usr/share/omarchy/themes/*/backgrounds/intros/*' 'usr/share/fonts/TTF/MapleMono-NF-CN-*Italic.ttf' \
  'usr/share/fonts/TTF/MapleMono-NF-CN-[!RB]*.ttf' 'usr/share/locale/[!e]*' 'usr/lib/firmware/rt*' 'usr/lib/*.a' 'usr/share/perl5/core_perl/pod' \
  'var/cache/*' 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*' >/w/logs/squash.log
ls -l /w/shell.squashfs; sha256sum /w/shell.squashfs | sed 's#/w/##' | tee /w/shell.squashfs.sha256
