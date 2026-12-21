#!/bin/bash
# Build only from the existing local Arch image and toolchain; no tablet access.
set -euo pipefail
root=/work/ram-chain-root-v4
if [ -n "${P613_RECOVERY_KEYS:-}" ]; then
    [ "$P613_RECOVERY_KEYS" = /keys ]
    root=/work/ram-chain-root-provisioned-v4
fi
out=/export
[ ! -e "$root" ] || { echo 'Refusing existing root stage'; exit 1; }
[ ! -e "$out/ram-systemd-diagnostic.cpio.gz" ] || { echo 'Refusing existing archive'; exit 1; }
[ -c /dev/loop-control ] || mknod /dev/loop-control c 10 237
for n in $(seq 0 63); do [ -b /dev/loop$n ] || mknod /dev/loop$n b 7 "$n"; done
loop=$(losetup --read-only --find --show /work/diagnostic-root-integrated.ext4)
mkdir -p /arch
trap 'umount /arch; losetup -d "$loop"' EXIT
mount -o ro,noload "$loop" /arch
mkdir -p "$root"/{usr/bin,usr/lib/systemd/system,usr/local/libexec,etc/systemd/system,root/.ssh,etc/dropbear,dev,proc,sys,run,tmp,usr/lib/p613-dropbear,var/log,var/lib,sys/kernel/config}
ln -s usr/bin "$root/bin"
ln -s usr/bin "$root/sbin"
ln -s usr/lib "$root/lib"
ln -s bin "$root/usr/sbin"
cp /bin/busybox "$root/usr/bin/busybox"
/bin/busybox --install -s "$root/usr/bin"
# Copy Arch executables and their transitive loader-resolved dependencies.
copy_with_libs() {
    local binary="$1"
    [ -f "/arch$binary" ]
    (cd /arch && cp -L --parents ".$binary" "$root")
    chroot /arch /usr/bin/ldd "$binary" > /tmp/p613-ldd
    ! grep -q 'not found' /tmp/p613-ldd
    while read -r lib; do (cd /arch && cp -L --parents ".$lib" "$root"); done < <(sed -n 's/.*=> \(\/[^ ]*\).*/\1/p; s@^[[:space:]]*\(/[^ ]*\).*@\1@p' /tmp/p613-ldd)
}
for binary in /usr/lib/systemd/systemd /usr/lib/systemd/systemd-executor /usr/lib/systemd/systemd-shutdown /usr/lib/systemd/systemd-udevd /usr/bin/systemctl /usr/bin/udevadm /usr/bin/systemd-analyze; do
    copy_with_libs "$binary"
done
# systemd uses dlopen() for these libraries: ldd on the executables alone omits them.
for library in libmount.so.1 libkmod.so.2 libblkid.so.1 libcap.so.2 libseccomp.so.2 libacl.so.1 libpcre2-8.so.0 libzstd.so.1 liblz4.so.1 liblzma.so.5 libaudit.so.1 libgcrypt.so.20 libgpg-error.so.0 libz.so.1; do
    copy_with_libs "/usr/lib/$library"
done
# Keep Debian Dropbear's loader/libraries separate from Arch's systemd libraries.
mkdir -p "$root/usr/sbin"
cp /usr/sbin/dropbear "$root/usr/bin/dropbear"
for lib in $(ldd /usr/sbin/dropbear | sed -n 's/.*=> \(\/[^ ]*\).*/\1/p; s@^[[:space:]]*\(/[^ ]*\).*@\1@p'); do
    cp -L "$lib" "$root/lib/p613-dropbear/"
done
# Dropbear re-execs itself for child connections; fix its interpreter and RPATH
# so child processes also use the isolated Debian loader/libraries.
patchelf --set-interpreter /lib/p613-dropbear/ld-linux-aarch64.so.1 --force-rpath --set-rpath /lib/p613-dropbear "$root/usr/bin/dropbear"
cp /arch/etc/os-release "$root/etc/os-release"
cp /project/initramfs/udhcpd.conf "$root/etc/udhcpd.conf"
cp /project/native/mainline/ram-root/units/* "$root/etc/systemd/system/"
install -m755 /project/native/mainline/ram-root/init "$root/init"
for script in storage-guard recovery vm-selftest; do install -m755 "/project/native/mainline/ram-root/$script" "$root/usr/local/libexec/p613-$script"; done
mkdir -p "$root/etc/p613-mainline" "$root/etc/udev/rules.d"
printf 'RAM_ONLY_NOT_FOR_FLASHING\n' >"$root/etc/p613-mainline/STATUS"
printf 'root:x:0:0:root:/root:/bin/sh\n' >"$root/etc/passwd"
printf 'root:!:1:0:99999:7:::\n' >"$root/etc/shadow"
printf 'root:x:0:\n' >"$root/etc/group"
printf 'hosts: files dns\npasswd: files\ngroup: files\nshadow: files\n' >"$root/etc/nsswitch.conf"
printf '127.0.0.1 localhost\n' >"$root/etc/hosts"
: >"$root/etc/fstab"
chmod 600 "$root/etc/shadow"
mknod "$root/dev/console" c 5 1
mknod "$root/dev/null" c 1 3
# Empty module/firmware/rules sets; no disk root, automount, grow or installer units.
ln -s /dev/null "$root/etc/systemd/system/systemd-modules-load.service"
ln -s /dev/null "$root/etc/systemd/system/systemd-remount-fs.service"
ln -s p613-diagnostic.target "$root/etc/systemd/system/default.target"
chroot "$root" /usr/lib/systemd/systemd --version >"$out/ram-systemd-version.txt"
chroot "$root" /usr/sbin/dropbear -V 2>"$out/ram-dropbear-version.txt"
chroot "$root" /usr/bin/env SYSTEMD_OFFLINE=1 /usr/bin/systemd-analyze --man=no verify p613-diagnostic.target p613-vm-selftest.service >"$out/unit-verification.txt" 2>&1
archive() { (cd "$root" && find . -print0 | LC_ALL=C sort -z | cpio --null -o --format=newc --owner=0:0 | gzip -n -9) >"$out/$1"; }
if [ -n "${P613_RECOVERY_KEYS:-}" ]; then
    [ -s /keys/authorized_keys ] && [ -s /keys/dropbear_ed25519_host_key ]
    grep -q '^ssh-ed25519 ' /keys/authorized_keys
    dropbearkey -y -f /keys/dropbear_ed25519_host_key >/dev/null
    install -m600 /keys/authorized_keys "$root/root/.ssh/authorized_keys"
    install -m600 /keys/dropbear_ed25519_host_key "$root/etc/dropbear/dropbear_ed25519_host_key"
    chmod 700 "$root/root/.ssh"
fi
archive ram-systemd-diagnostic.cpio.gz
if [ -z "${P613_RECOVERY_KEYS:-}" ]; then
# A separate fixture adds automatic assertions/poweroff; never package it for tablet.
touch "$root/etc/p613-mainline/VM_SELFTEST_ONLY"
mkdir "$root/etc/systemd/system/p613-diagnostic.target.wants"
ln -s ../p613-vm-selftest.service "$root/etc/systemd/system/p613-diagnostic.target.wants/"
archive ram-systemd-vm-fixture.cpio.gz
rm "$root/etc/p613-mainline/VM_SELFTEST_ONLY" "$root/etc/systemd/system/p613-diagnostic.target.wants/p613-vm-selftest.service"
rmdir "$root/etc/systemd/system/p613-diagnostic.target.wants"
fi
sha256sum "$out"/*.cpio.gz >"$out/SHA256SUMS"
du -sb "$root" >"$out/ram-root-expanded-size.txt"
umount /arch
losetup -d "$loop"
trap - EXIT
