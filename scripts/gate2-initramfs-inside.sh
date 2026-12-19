#!/bin/bash
set -euo pipefail
[ ! -e /out/diagnostic-initramfs.cpio.gz ] || exit 1
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p "$root"/{bin,sbin,usr/bin,usr/sbin,etc/dropbear,root/.ssh,dev,proc,sys,run,tmp}
mknod "$root/dev/console" c 5 1
mknod "$root/dev/null" c 1 3
cp /bin/busybox "$root/bin/busybox"
/bin/busybox --install -s "$root/bin"
cp /usr/sbin/dropbear "$root/usr/sbin/dropbear"
for lib in $(ldd /usr/sbin/dropbear | sed -n 's/.*=> \(\/[^ ]*\).*/\1/p; s@^[[:space:]]*\(/[^ ]*\).*@\1@p'); do
    cp -L --parents "$lib" "$root"
done
install -m755 /project/native/mainline/init "$root/init"
cp /project/initramfs/udhcpd.conf "$root/etc/udhcpd.conf"
printf 'root:x:0:0:root:/root:/bin/sh\n' >"$root/etc/passwd"
printf 'root:!:1:0:99999:7:::\n' >"$root/etc/shadow"
printf 'root:x:0:\n' >"$root/etc/group"
printf 'hosts: files dns\n' >"$root/etc/nsswitch.conf"
printf '127.0.0.1 localhost\n' >"$root/etc/hosts"
chmod 600 "$root/etc/shadow"
# Validate userspace linkage without executing init or touching sysfs/devices.
chroot "$root" /bin/busybox true
chroot "$root" /usr/sbin/dropbear -V 2>/out/dropbear-version.txt
find "$root" -type f -exec chmod go-w {} +
(cd "$root" && find . -print0 | LC_ALL=C sort -z | cpio --null -o --format=newc --owner=0:0 | gzip -n -9) >/out/diagnostic-initramfs.cpio.gz
zcat /out/diagnostic-initramfs.cpio.gz | cpio -it >/out/initramfs-files.txt
sha256sum /out/diagnostic-initramfs.cpio.gz >/out/diagnostic-initramfs.sha256
