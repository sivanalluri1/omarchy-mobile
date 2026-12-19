#!/bin/bash
# Resume validation of our existing local ext4 FILE, never recreate or flash it.
set -euo pipefail
image=/out/diagnostic-root.ext4
[ -f "$image" ] && [ ! -L "$image" ]
[ -c /dev/loop-control ] || mknod /dev/loop-control c 10 237
for n in $(seq 0 63); do [ -b /dev/loop$n ] || mknod /dev/loop$n b 7 "$n"; done
loop=$(losetup --find --show "$image")
mkdir -p /target
cleanup() {
    if mountpoint -q /target; then
        chroot /target /usr/bin/gpgconf --homedir /etc/pacman.d/gnupg --kill all 2>/dev/null || true
        umount -R /target
    fi
    losetup -d "$loop"
}
trap cleanup EXIT
mount "$loop" /target
[ -f /target/etc/p613-mainline/STATUS ] || { echo 'Not the Gate 2 diagnostic root'; exit 1; }
mount --rbind /dev /target/dev
mount --make-rslave /target/dev
mount -t proc proc /target/proc
mount -t sysfs -o ro sysfs /target/sys
chroot /target /usr/bin/env SYSTEMD_OFFLINE=1 /bin/bash -s <<'ARCH'
set -euo pipefail
mapfile -t generic < <(pacman -Qq | grep '^linux-firmware' || true)
if [ "${#generic[@]}" -gt 0 ]; then pacman -Rdd --noconfirm "${generic[@]}"; fi
systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target suspend-then-hibernate.target
mkdir -p /etc/systemd/logind.conf.d /etc/ssh/sshd_config.d
cat >/etc/systemd/logind.conf.d/90-p613-diagnostic.conf <<'CONF'
[Login]
HandlePowerKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
IdleAction=ignore
CONF
cat >/etc/ssh/sshd_config.d/90-p613-diagnostic.conf <<'CONF'
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
AllowTcpForwarding no
CONF
/usr/lib/systemd/systemd --version >/root/gate2-systemd-version.txt
Hyprland --version >/root/gate2-hyprland-version.txt
pacman -Q >/root/gate2-package-versions.txt
pacman -Dk >/root/gate2-dependency-check.txt
# Cache/package payloads are disposable after signature-checked installation.
find /var/cache/pacman/pkg -maxdepth 1 -type f -delete
ARCH
mkdir -p /target/etc/p613-mainline /target/opt/omamobile-source
cp /project/configs/mainline/{firmware-requirements.json,omamobile-gta4xlveu.device.conf} /target/etc/p613-mainline/
# Keep upstream sources as a source archive separately; do not activate an
# unqualified phone session, amplifier, radio or boot-update service in this root.
cp /target/root/gate2-* /out/
chroot /target /usr/bin/gpgconf --homedir /etc/pacman.d/gnupg --kill all || true
sync
umount /target/proc
umount /target/sys
umount -R /target/dev
umount /target
losetup -d "$loop"
trap - EXIT
e2fsck -fn "$image"
sha256sum "$image" >/out/diagnostic-root.ext4.sha256
zstd -T2 -6 "$image" -o /out/diagnostic-root.ext4.zst
sha256sum /out/diagnostic-root.ext4.zst >/out/diagnostic-root.ext4.zst.sha256
