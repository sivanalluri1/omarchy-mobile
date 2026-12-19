#!/bin/bash
# Build a diagnostic filesystem FILE in /out; never install to a device.
set -euo pipefail
image=/out/diagnostic-root.ext4
[ ! -e "$image" ] || { echo 'Refusing to overwrite root image'; exit 1; }
[ -f /downloads/ArchLinuxARM-aarch64-latest.tar.gz ]
mkdir -p /target
[ -c /dev/loop-control ] || mknod /dev/loop-control c 10 237
for n in $(seq 0 63); do [ -b /dev/loop$n ] || mknod /dev/loop$n b 7 "$n"; done
truncate -s 8G "$image"
mkfs.ext4 -F -L p613-gate2-diagnostic "$image"
loop=$(losetup --find --show "$image")
cleanup() {
    if mountpoint -q /target; then
        chroot /target /usr/bin/gpgconf --homedir /etc/pacman.d/gnupg --kill all 2>/dev/null || true
        umount -R /target
    fi
    losetup -d "$loop"
}
trap cleanup EXIT
mount "$loop" /target
bsdtar --numeric-owner -xpf /downloads/ArchLinuxARM-aarch64-latest.tar.gz -C /target
mount --rbind /dev /target/dev
mount --make-rslave /target/dev
mount -t proc proc /target/proc
mount -t sysfs -o ro sysfs /target/sys
rm -f /target/etc/resolv.conf
cp /etc/resolv.conf /target/etc/resolv.conf
chroot /target /usr/bin/env SYSTEMD_OFFLINE=1 /bin/bash -s <<'ARCH'
set -euo pipefail
pacman-key --init
pacman-key --populate archlinuxarm
pacman -Syu --noconfirm --needed archlinuxarm-keyring
pacman -S --noconfirm --needed systemd dbus openssh seatd foot wayland-utils mesa vulkan-freedreno hyprland networkmanager python alsa-utils pipewire wireplumber
if pacman -Q linux-aarch64 >/dev/null 2>&1; then pacman -Rdd --noconfirm linux-aarch64; fi
id omarchy >/dev/null 2>&1 || useradd -m -u 1100 -s /bin/bash omarchy
passwd -l root
passwd -l alarm 2>/dev/null || true
passwd -l omarchy
mkdir -p /etc/p613-mainline
printf '%s\n' 'OFFLINE DIAGNOSTIC ROOT — NO FIRMWARE, NO BOOT AUTHORIZATION' >/etc/p613-mainline/STATUS
# No per-tablet keys, Wi-Fi credentials, unsigned firmware substitutes or writers.
# Generic SSH defaults must be tightened before a later hardware admission.
systemctl disable sshd.service NetworkManager.service 2>/dev/null || true
systemctl mask systemd-firstboot.service systemd-growfs-root.service systemd-repart.service
pacman -Q >/root/gate2-package-versions.txt
/usr/lib/systemd/systemd --version >/root/gate2-systemd-version.txt
Hyprland --version >/root/gate2-hyprland-version.txt
pacman -Qkk >/root/gate2-package-integrity.txt 2>&1 || true
ARCH
cp /target/root/gate2-* /out/
chroot /target /usr/bin/gpgconf --homedir /etc/pacman.d/gnupg --kill all || true
sync
umount /target/proc
umount /target/sys
umount -R /target/dev
umount /target
losetup -d "$loop"
trap - EXIT
# Offline filesystem check after unmounting, no repair needed/attempted.
e2fsck -fn "$image"
sha256sum "$image" >/out/diagnostic-root.ext4.sha256
