#!/bin/bash
# Adds the persistent-root step to the provisioned rescue ramdisk (/in.gz).
# /out gets the tablet ramdisk; /vm gets the same one with a VM disk layout.
set -euo pipefail
mkdir /r; cd /r; gzip -dc /in.gz | cpio -idm --quiet
cmp init /repo/native/mainline/ram-root/init
install -m755 /repo/native/mainline/persistent-root/init init
install -m644 /repo/native/mainline/persistent-root/boot-root usr/local/libexec/p613-boot-root
pack() { find . -print0 | LC_ALL=C sort -z | cpio --null -o --quiet --format=newc --owner=0:0 | gzip -n -9 >"$1"; }
printf 'ROOT_DISK=sda\nROOT_PARTN=31\nROOT_SECTORS=102829816\n' >etc/p613-root.conf
pack /out/persistent-ramdisk.cpio.gz
printf 'ROOT_DISK=vda\nROOT_PARTN=31\nROOT_SECTORS=65536\n' >etc/p613-root.conf
pack /vm/ramdisk.cpio.gz
ls -l /out /vm; sha256sum /out/persistent-ramdisk.cpio.gz
