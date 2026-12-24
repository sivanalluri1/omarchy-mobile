#!/bin/bash
# Boots the persistent init in ARM64 VMs against small fixture disks. No tablet.
#   disks: in the Arch build container (sfdisk); run: in the QEMU container.
set -uo pipefail
V=/tmp/v; mkdir -p $V
if [ "$1" = disks ]; then
cat >/w-init <<'I'
#!/bin/busybox sh
b=/bin/busybox
exec >/dev/ttyAMA0 2>&1
echo "ROOT_STARTED pid=$$ mark=$($b cat /var/lib/omamobile/root-boot-pending)"
for r in /sys/class/block/vd*/ro; do echo "RO $r $($b cat $r)"; done
[ -e /dev/vda ] && echo NODE_PRESENT || echo NODE_REMOVED
$b mount -o remount,rw / && echo REMOUNT_OK && echo x >/probe && $b sync
$b dd if=/dev/zero of=/dev/vda1 bs=512 count=1 2>/dev/null && echo EFS_WRITTEN || echo EFS_REFUSED
$b mount -o remount,ro /; $b poweroff -f
I
mk() { # NAME LABEL: disk with efs (31 MiB in) and userdata as partition 31
  local d=$V/$1.img t=$V/$1.root
  mkdir -p $t/{usr/lib/systemd,usr/bin,dev,proc,sys,run,var/lib/omamobile}; ln -s usr/bin $t/bin
  cp /vm/busybox $t/usr/bin/; cp /w-init $t/usr/lib/systemd/systemd; chmod 755 $t/usr/lib/systemd/systemd
  [ -z "${3:-}" ] || echo "$3" >$t/var/lib/omamobile/root-boot-pending
  truncate -s 32M $V/$1.fs; mkfs.ext4 -q -L "$2" -d $t $V/$1.fs
  truncate -s 48M $d
  sfdisk -q $d <<P
label: gpt
1 : start=2048, size=8192, name=efs
31 : start=16384, size=${4:-65536}, name=userdata
P
  mkdir -p /vm/disks; dd if=$V/$1.fs of=$d bs=512 seek=16384 conv=notrunc status=none
  cp --sparse=always $d /vm/disks/
}
mk good omamobile-root; mk third omamobile-root 2; mk spent omamobile-root 3; mk label other-label; mk size omamobile-root '' 61440
exit
fi
cp /vm/disks/*.img $V/; gzip -dc /k/Image.gz >$V/Image
run() { timeout ${2:-75} qemu-system-aarch64 -accel tcg,thread=multi -machine virt,gic-version=3 -cpu max -smp 2 -m 1024 -nographic -nodefaults \
  -serial stdio -monitor none -no-reboot -kernel $V/Image -initrd /vm/ramdisk.cpio.gz -drive if=none,id=d,file=$V/$1.img,format=raw \
  -device virtio-blk-device,drive=d -append 'console=ttyAMA0 p613.mode=diagnostic panic=-1' >/vm/$1.log 2>&1; }
before=$(for n in good third spent label size; do dd if=$V/$n.img bs=512 skip=2048 count=8192 status=none | sha256sum; done)
for n in good third spent label size; do run $n & done; wait
after=$(for n in good third spent label size; do dd if=$V/$n.img bs=512 skip=2048 count=8192 status=none | sha256sum; done)
rc=0; ok() { if "${@:2}"; then echo "ok   $1"; else echo "FAIL $1"; rc=1; fi; }
has() { grep -q "$2" /vm/$1.log; }; hasnt() { ! grep -q "$2" /vm/$1.log; }
mark() { dd if=$V/$1.img bs=512 skip=16384 count=65536 status=none of=$V/$1.fs; debugfs -R 'cat /var/lib/omamobile/root-boot-pending' $V/$1.fs 2>/dev/null; }
ok 'good: root starts as PID 1, mark 1' has good 'ROOT_STARTED pid=1 mark=1'
ok 'good: efs read-only' has good 'RO /sys/class/block/vda1/ro 1'
ok 'good: userdata writable' has good 'RO /sys/class/block/vda31/ro 0'
ok 'good: whole-disk node gone' has good NODE_REMOVED
ok 'good: remount rw' has good REMOUNT_OK
ok 'good: efs write refused' has good EFS_REFUSED
ok 'third: still starts, mark 3' has third 'ROOT_STARTED pid=1 mark=3'
ok 'spent: rescue instead' has spent '3 starts did not finish: rescue'
ok 'spent: root not started' hasnt spent ROOT_STARTED
ok 'spent: mark cleared' [ -z "$(mark spent)" ]
ok 'spent: rescue system runs' has spent 'p613-storage-guard\|Continuous empty-allowlist'
ok 'spent: closed again' hasnt spent 'could not make userdata read-only'
ok 'label: refused' has label 'not an ext4 file system labelled'
ok 'label: rescue system runs' has label 'Continuous empty-allowlist'
ok 'size: refused' has size 'not where it is expected'
ok 'efs bytes unchanged everywhere' [ "$before" = "$after" ]
exit $rc
