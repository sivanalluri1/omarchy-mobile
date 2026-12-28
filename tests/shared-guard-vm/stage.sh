set -e; apk add -q --no-cache cpio busybox-static >/dev/null; s=/s; mkdir -p $s
apk --root $s --initdb --no-cache --repositories-file /etc/apk/repositories --keys-dir /etc/apk/keys add -q alpine-baselayout busybox dropbear iproute2 util-linux e2fsprogs e2fsprogs-extra kmod >/dev/null 2>&1 || true
[ -x $s/sbin/blockdev ] && [ -x $s/sbin/e2fsck ] && [ -e $s/usr/sbin/dumpe2fs -o -e $s/sbin/dumpe2fs ]
mkdir -p $s/proc $s/sys $s/dev $s/run $s/newroot; cp /in/init $s/init.real; cp /bin/busybox.static /v/busybox; chmod 755 $s/init.real
mk() { name=$1 list=$2 wrap=$3 label=$4 mode=$5; rm -f $s/etc/omamobile-* $s/init; mkdir -p $s/etc
 [ "$list" = NONE ] || printf '%s\n' "$list" >$s/etc/omamobile-ufs-rw; echo running >$s/etc/omamobile-ufs-rw-slot; echo no >$s/etc/omamobile-usb-recovery
 [ -z "$label" ] || echo $label >$s/etc/omamobile-root-label; [ -z "$mode" ] || echo $mode >$s/etc/omamobile-root-mode
 cp /in/$wrap $s/init; chmod 755 $s/init; (cd $s; find . | cpio -o -H newc --quiet | gzip -1 >/v/$name.cpio.gz); }
mk userdata userdata wait-init omamobile-root
mk late userdata init omamobile-root
mk nolist NONE wait-init omamobile-root
mk slotform 'boot_b dtbo_b userdata' wait-init omamobile-root
mk plain 'boot dtbo userdata' wait-init omamobile-root
mk badlabel userdata wait-init omamobile-root
mk held userdata wait-init omamobile-root persistent-development
mk control userdata control-init
ls -la /v
