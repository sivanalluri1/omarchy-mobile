set -e; cd /v; rm -rf base; mkdir base
while read t n sz bs; do [ $t = D ] || continue; truncate -s $((sz*512)) base/$n.img
 { echo "label: gpt"; echo "first-lba: 6"; awk -v n=$n '$1=="P"&&$2==n{printf "%s : start=%d, size=%d, name=\"%s\"\n",$4,$5/8,$6/8,$7}' /in/layout.txt; } | sfdisk -q --sector-size 4096 --no-reread --no-tell-kernel base/$n.img
done </in/layout.txt
# a distinct marker in the first and last block of every partition but userdata
awk '$1=="P"&&$7!="userdata"{print $2,$3,$5/8,$6/8,$7}' /in/layout.txt | while read d p st n name; do
 for o in $st $((st+n-1)); do printf "MARK $p $name $o" | dd of=base/$d.img bs=4096 seek=$o conv=notrunc,sync status=none; done; done
r=/tmp/r; mkdir -p $r/usr/lib/systemd $r/usr/bin $r/dev $r/proc $r/sys $r/run $r/var/lib/omamobile; ln -s usr/bin $r/bin; cp busybox $r/usr/bin/; cp /in/root-init $r/usr/lib/systemd/systemd; chmod 755 $r/usr/lib/systemd/systemd $r/usr/bin/busybox
U=$(awk '$7=="userdata"{print $5*512, $6/8}' /in/layout.txt); set -- $U
fs() { mkfs.ext4 -q -F -b 4096 -L "$1" -E offset=$OFF,lazy_itable_init=1,lazy_journal_init=1 -d $r $2 $BL; }
OFF=$1 BL=$2
cp --sparse=always base/sda.img base/sda-badlabel.img; fs other-label base/sda-badlabel.img; fs omamobile-root base/sda.img
cp --sparse=always /v/base/sda.img /v/base/sda-tmp.img; rm base/sda-tmp.img
echo prev >$r/var/lib/omamobile/root-boot-pending; rm -f base/sda-held.img; cp --sparse=always base/sda.img base/sda-held.img; fs omamobile-root base/sda-held.img
sfdisk --sector-size 4096 -l base/sda.img | tail -3; du -sh base
