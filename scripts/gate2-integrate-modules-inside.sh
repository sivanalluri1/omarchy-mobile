#!/bin/bash
# Local-file integration in Linux scratch storage. No device or installer path.
set -euo pipefail
image=/work/diagnostic-root-integrated.ext4
[ ! -e "$image" ] || { echo 'Refusing to overwrite integrated root'; exit 1; }
[ -s /incoming/diagnostic-root.ext4.zst.sha256 ]
expected=$(awk 'NR==1 {print $1}' /incoming/diagnostic-root.ext4.zst.sha256)
[ "${#expected}" = 64 ]
printf '%s  %s\n' "$expected" /incoming/diagnostic-root.ext4.zst | sha256sum -c -
zstd -t /incoming/diagnostic-root.ext4.zst
zstd -d --sparse /incoming/diagnostic-root.ext4.zst -o "$image"
[ -c /dev/loop-control ] || mknod /dev/loop-control c 10 237
for n in $(seq 0 63); do [ -b /dev/loop$n ] || mknod /dev/loop$n b 7 "$n"; done
loop=$(losetup --find --show "$image")
mkdir -p /target
cleanup() {
    if mountpoint -q /target; then umount -R /target; fi
    losetup -d "$loop"
}
trap cleanup EXIT
mount "$loop" /target
[ -f /target/etc/p613-mainline/STATUS ]
release=$(find /kernel/out/modules-install/lib/modules -mindepth 1 -maxdepth 1 -type d -printf '%f\n')
[ "$release" = 7.3.3-gta4xlve ]
mkdir -p /target/usr/lib/modules
cp -a /kernel/out/modules-install/lib/modules/. /target/usr/lib/modules/
rm -f "/target/usr/lib/modules/$release/build" "/target/usr/lib/modules/$release/source"
depmod -e -E /kernel/out/Module.symvers -b /target "$release"
mkdir -p /target/etc/modprobe.d
cat >/target/etc/modprobe.d/90-p613-unprovisioned.conf <<'CONF'
# Offline diagnostic root: firmware-dependent services are not admitted.
# Explicit provisioning/review must replace this policy before these load.
install hci_uart /usr/bin/false
install ath10k_snoc /usr/bin/false
install qcom_q6v5_mss /usr/bin/false
install qcom_q6v5_pas /usr/bin/false
install qcom_q6v5_adsp /usr/bin/false
CONF
mount --rbind /dev /target/dev
mount --make-rslave /target/dev
mount -t proc proc /target/proc
mount -t sysfs -o ro sysfs /target/sys
chroot /target /usr/bin/env SYSTEMD_OFFLINE=1 /usr/bin/systemd-analyze --man=no verify sshd.service NetworkManager.service > /export/service-verification.txt 2>&1
chroot /target /usr/bin/env SYSTEMD_OFFLINE=1 /usr/bin/pacman -Dk > /export/dependency-verification.txt
cp /target/root/gate2-package-versions.txt /export/
printf '%s\n' "$release" >/export/kernelrelease.txt
find "/target/usr/lib/modules/$release" -name '*.ko.zst' | wc -l >/export/module-count.txt
fstrim /target >/export/root-trim.txt 2>&1 || true
sync
umount /target/proc
umount /target/sys
umount -R /target/dev
umount /target
losetup -d "$loop"
trap - EXIT
e2fsck -fn "$image"
sha256sum "$image" >/export/diagnostic-root-integrated.ext4.sha256
zstd -T2 -6 "$image" -o /export/diagnostic-root-integrated.ext4.zst
sha256sum /export/diagnostic-root-integrated.ext4.zst >/export/diagnostic-root-integrated.ext4.zst.sha256
