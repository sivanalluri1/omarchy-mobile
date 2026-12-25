#!/bin/bash
# Starts the real root image in an ARM64 VM: sda with modemst1 and userdata as
# partition 31. No tablet. disk: Arch container; run: QEMU container.
set -uo pipefail
D=/d/disk.img; S=$(($(stat -c %s ${IMG:-/pv/root.img}) / 512))
case $1 in
disk)
  rm -f $D; truncate -s $(((S + 32768) * 512)) $D
  printf 'label: gpt\n1 : start=2048, size=8192, name=modemst1\n31 : start=16384, size=%s, name=userdata\n' $S | sfdisk -q $D
  dd if=${IMG:-/pv/root.img} of=$D bs=1M seek=8 conv=notrunc,sparse status=none
  mkdir /r; cd /r; gzip -dc /pv/persistent-ramdisk.cpio.gz | cpio -idm --quiet
  sed -i "s/^ROOT_SECTORS=.*/ROOT_SECTORS=$S/" etc/p613-root.conf; cat etc/p613-root.conf
  find . -print0 | cpio --null -o --quiet --format=newc | gzip -1 >/d/ramdisk.gz ;;
run)
  gzip -dc /k/Image.gz >/tmp/Image
  timeout ${T:-280} qemu-system-aarch64 -accel tcg,thread=multi -machine virt,gic-version=3 -cpu max,pauth-impdef=on -smp 6 -m 3072 -nographic -nodefaults \
    -serial stdio -monitor none -no-reboot -kernel /tmp/Image -initrd /d/ramdisk.gz -device qemu-xhci -drive if=none,id=d,file=$D,format=raw,cache=unsafe \
    -device usb-storage,drive=d -append 'console=ttyAMA0 p613.mode=diagnostic panic=-1 systemd.show_status=1' >/vm/root.log 2>&1
  echo "qemu rc=$?" ;;
look)
  dd if=$D of=/tmp/fs bs=1M skip=8 conv=sparse status=none; mkdir -p /m
  e2fsck -fy /tmp/fs | tail -2; debugfs -R 'cat /var/lib/omamobile/root-boot-pending' /tmp/fs 2>/dev/null; echo "(mark above, empty = finished)"
  debugfs -R 'rdump /var/log/journal /m' /tmp/fs 2>/dev/null
  journalctl -D /m/journal --no-pager -o short-monotonic >/vm/journal.txt; wc -l /vm/journal.txt ;;
esac
