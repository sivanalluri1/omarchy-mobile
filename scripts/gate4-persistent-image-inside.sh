#!/bin/bash
# Tablet settings, checks, then the ext4 image for userdata.
set -euo pipefail
P=/p; H=$P/home/tablet
if [ "${1:-}" != image ]; then
systemctl --root=$P enable sddm bluetooth >/dev/null 2>&1
sed -i 's/^local omarchy_monitor_scale = .*/local omarchy_monitor_scale = 1.6/; s/^local omarchy_gdk_scale = .*/local omarchy_gdk_scale = 1/' $H/.config/hypr/monitors.lua
chroot $P ufw allow in on usb0 to any port 67 proto udp >/dev/null 2>&1 || true
rm -f $P/var/log/pacman.log.* ; rm -rf $P/var/cache/pacman/pkg/* $P/var/log/journal/*
fi
rc=0; ok() { if "${@:2}"; then echo "ok   $1"; else echo "FAIL $1"; rc=1; fi; }
en() { [ -n "$(find $P/etc/systemd/system -name "$1" -type l | head -1)" ]; }
for u in sshd.service NetworkManager.service systemd-networkd.service ufw.service display-manager.service rmtfs.service tqftpserv.service omamobile-gta4xlveu-usb.service omamobile-gta4xlveu-storage-guard.service omamobile-gta4xlveu-boot-ok.service; do ok "enabled $u" en $u; done
ok 'no trial timer or guard left' [ -z "$(find $P/etc/systemd $P/usr/lib/p613 -name 'p613-*' 2>/dev/null)" ]
ok 'usb0 ssh and dhcp allowed' [ "$(grep -cE 'usb0 -p (tcp --dport 22|udp --dport 67)' $P/etc/ufw/user.rules)" = 2 ]
ok 'root key only' [ "$(wc -l <$P/root/.ssh/authorized_keys)" = 1 ]
ok 'root locked' grep -qE '^root:[!*]' $P/etc/shadow
ok 'no saved Wi-Fi' [ -z "$(ls -A $P/etc/NetworkManager/system-connections)" ]
ok 'user' grep -q '^tablet:x:1000' $P/etc/passwd
ok 'fstab' grep -q '^LABEL=omamobile-root  /  ext4' $P/etc/fstab
ok 'scale' grep -q 'scale = 1.6' $H/.config/hypr/monitors.lua
ok 'speaker ceiling' grep -q "Control' 98" $P/usr/share/alsa/ucm2/Samsung/gta4xlve/HiFi.conf
ok 'rmtfs stays read-only' grep -qx 'ExecStart=/usr/bin/rmtfs -r -P -s' $P/usr/lib/systemd/system/rmtfs.service.d/10-gta4xlveu.conf
ok 'radio files' bash -c "$P/usr/lib/omamobile/gta4xlveu-radio-check $P 2>&1 | grep -v 'no partition' | grep -q . && exit 1; exit 0"
ok 'ufw modules' [ "$(find $P/usr/lib/modules/7.3.3-gta4xlve -name 'ip6t_rt.ko*' -o -name 'xt_limit.ko*' -o -name 'xt_hl.ko*' | wc -l)" = 3 ]
ok 'firstboot finished' [ ! -e $P/etc/omamobile/firstboot.conf ]
ok 'marker folder' [ ! -e $P/var/lib/omamobile/root-boot-pending ]
ok 'packages intact' pacman -r $P -Dk -q
chroot $P systemd-analyze --man=no verify omamobile-gta4xlveu-{usb,storage-guard,boot-ok}.service 2>&1 | head
[ $rc = 0 ] || exit 1
[ "${1:-}" = image ] || exit 0
used=$(du -sx --block-size=1M $P | cut -f1); size=$((used * 11 / 10 + 512))
rm -f /out/root.img; truncate -s ${size}M /out/root.img
mkfs.ext4 -q -L omamobile-root -m 1 -d $P /out/root.img; e2fsck -fn /out/root.img | tail -1
dumpe2fs -h /out/root.img 2>/dev/null | grep -E 'volume name|features|Block count|Block size'
