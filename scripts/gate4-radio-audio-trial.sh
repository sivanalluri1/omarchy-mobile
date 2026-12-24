#!/bin/bash
# Attended RAM-only speaker and Wi-Fi trial on the mainline diagnostic boot.
# Nothing is written to tablet storage. Usage: gate4-radio-audio-trial.sh setup|audio|wifi
set -euo pipefail
G=/Volumes/OmarchyGate2
LOG=$G/private/gate4-trial
T() { ssh -F $G/private/recovery-keys/ssh_config -o ConnectTimeout=5 p613-mainline "$@"; }
MASK='s/([0-9a-fA-F]{2}:){5}[0-9a-fA-F]{2}/MAC/g'

setup() {
  T 'cat >/run/deadline && chmod 700 /run/deadline' <$G/build/input-probes-mainline/mainline-recovery-deadline
  [[ $(T sha256sum /run/deadline | cut -d' ' -f1) == $(shasum -a 256 <$G/build/input-probes-mainline/mainline-recovery-deadline | cut -d' ' -f1) ]]
  T "/run/deadline ${DEADLINE:-300} >/run/deadline.log 2>&1 </dev/null & sleep 1; cat /run/deadline.log; ps | grep '[d]eadline'"
  T 'mkdir -p /dev/disk/by-partlabel; for u in /sys/class/block/sd*/uevent; do n=$(sed -n "s/^PARTNAME=//p" $u); [ -z "$n" ] || ln -sf /dev/$(basename $(dirname $u)) /dev/disk/by-partlabel/$n; done; ls /dev/disk/by-partlabel | wc -l'
  T 'uname -a; n=0; w=0; for r in /sys/class/block/sd*/ro; do n=$((n+1)); [ "$(cat $r)" = 1 ] || w=$((w+1)); done; echo "ufs_nodes=$n writable=$w"; [ $n -gt 0 ] && [ $w = 0 ]
     for p in boot dtbo recovery vbmeta vbmeta_system; do echo "$p $(sha256sum /dev/disk/by-partlabel/$p | cut -d" " -f1)"; done'
  T 'mkdir -p /mnt/fw /mnt/t && mount -t tmpfs -o size=256M tmpfs /mnt/fw && mount -t tmpfs -o size=64M tmpfs /mnt/t'
  COPYFILE_DISABLE=1 tar --no-xattrs -C $G/private/gate4-firmware-stage-wifi -cf - qcom ath10k | T 'tar -C /mnt/fw -xf -'
  for f in regulatory.db regulatory.db.p7s; do T "cat >/mnt/fw/$f" <$G/build/gate4-tools/$f-upstream; done
  T 'tar -C /mnt/t -xzf -' <$G/build/gate4-tools/tools.tar.gz
  COPYFILE_DISABLE=1 tar --no-xattrs -C "$MODS" -cf - lib/modules | T 'tar -C / -xf -'
  T 'printf %s /mnt/fw >/sys/module/firmware_class/parameters/path
     for d in proc sys dev run; do mount --rbind /$d /mnt/t/$d; done; mount --bind /mnt/fw /mnt/t/mnt/fw
     find /mnt/fw -type f | wc -l; free -m | head -2'
}

audio() {
  T 'modprobe qcom_q6v5_pas; sleep 7
     cat /proc/asound/cards; for r in /sys/class/remoteproc/*; do echo "$(cat $r/name) $(cat $r/state)"; done
     cat /sys/kernel/debug/gpio 2>/dev/null | grep -iE "gpio-?94|shared" ; ls -l /sys/bus/i2c/drivers/tas2562/
     dmesg | grep -iE "tas25|gpio.shared|afe|va_macro|asoc|sm8250" | tail -40
     chroot /mnt/t amixer -c0 controls | grep -iE "Left |Right |QUIN_MI2S_RX.*MultiMedia1.$"
     chroot /mnt/t aplay -l'
}

wifi() {
  T 'modprobe ath10k_snoc
     for n in modemst1 modemst2 fsg fsc; do b=$(basename $(readlink -f /dev/disk/by-partlabel/$n)); [ "$(cat /sys/class/block/$b/ro)" = 1 ] || { echo "$n writable"; exit 1; }; done
     chroot /mnt/t /usr/bin/tqftpserv -d >/run/tqftp.log 2>&1 </dev/null &
     sleep 1
     chroot /mnt/t /usr/bin/rmtfs -r -P -s -v >/run/rmtfs.log 2>&1 </dev/null &
     sleep 15; ps | grep -E "[r]mtfs|[t]qftp"
     for r in /sys/class/remoteproc/*; do echo "$(cat $r/name) $(cat $r/state)"; done
     echo == dmesg; dmesg | grep -iE "ath10k|remoteproc0|q6v5|mpss|wlan|cfg80211|regulatory|pdr" | tail -40
     echo == tqftp; tail -30 /run/tqftp.log; echo == rmtfs; tail -15 /run/rmtfs.log
     ls /sys/class/net; chroot /mnt/t qrtr-lookup | head -40'
}

case ${1:-} in
  setup) MODS=$(mktemp -d); trap 'rm -rf "$MODS"' EXIT
         tar -C "$MODS" -xf $G/build/gate4-kernel/modules.tar; setup ;;
  audio|wifi) "$1" ;;
  *) echo "usage: $0 setup|audio|wifi" >&2; exit 2 ;;
esac 2>&1 | sed -E "$MASK" | tee -a $LOG/${1}.log
