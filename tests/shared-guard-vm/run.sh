cd /v; gzip -dc /in/Image.gz >Image; rm -rf run; mkdir run
fp() { # every marker block and both partition tables
 for d in sda sdb sdc sdd sde sdf; do f=$1/$d.img; e=$(( $(stat -c %s $f)/4096 )); { dd if=$f bs=4096 count=6; dd if=$f bs=4096 skip=$((e-5)); } 2>/dev/null | sha256sum
  awk -v n=$d '$1=="P"&&$2==n&&$7!="userdata"{print $5/8; print $5/8+$6/8-1}' /in/layout.txt | while read o; do dd if=$f bs=4096 skip=$o count=1 2>/dev/null | sha256sum; done; done | sha256sum; }
one() { c=$1; mkdir run/$c; for d in sdb sdc sdd sde sdf; do cp --sparse=always base/$d.img run/$c/; done; s=sda; [ -f base/sda-$c.img ] && s=sda-$c; cp --sparse=always base/$s.img run/$c/sda.img
 a=""; i=0; for d in sda sdb sdc sdd sde sdf; do a="$a -drive if=none,id=$d,file=run/$c/$d.img,format=raw,cache=unsafe -device scsi-hd,bus=u.0,scsi-id=0,lun=$i,drive=$d,logical_block_size=4096,physical_block_size=4096"; i=$((i+1)); done
 before=$(fp run/$c); t0=$(date +%s)
 timeout $T qemu-system-aarch64 -accel tcg,thread=multi -machine virt,gic-version=3 -cpu max -smp 2 -m 768 -nographic -nodefaults -serial stdio -monitor none -no-reboot -kernel Image -initrd $c.cpio.gz -device qemu-xhci,id=x -device usb-bot,id=u,bus=x.0 $a -append "console=ttyAMA0 usb-storage.delay_use=$( [ $c = late ] && echo 6 || echo 0) panic=-1 loglevel=7" >run/$c.log 2>&1 </dev/null
 [ "$before" = "$(fp run/$c)" ] && echo UNCHANGED >run/$c.fp || echo CHANGED >run/$c.fp; echo "$c $(( $(date +%s)-t0 ))s $(cat run/$c.fp)"; rm -rf run/$c; }
T=${T:-100}; for c in ${CASES:-userdata late control plain}; do one $c & done; wait
