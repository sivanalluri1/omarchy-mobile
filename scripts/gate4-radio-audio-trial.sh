#!/bin/bash
# Attended RAM-only speaker and Wi-Fi trial on the mainline diagnostic boot.
# Nothing is written to tablet storage. Usage: gate4-radio-audio-trial.sh setup|audio|wifi|join
# join needs SSID_FILE and PSK_FILE; the values go over stdin into tablet RAM only.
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
     # The modem can stall once and be restarted by the kernel (about 45 s).
     for i in $(seq 1 60); do [ -e /sys/class/net/wlan0 ] && break; sleep 1; done; echo "wlan0_wait_s=$i"; ps | grep -E "[r]mtfs|[t]qftp"
     for r in /sys/class/remoteproc/*; do echo "$(cat $r/name) $(cat $r/state)"; done
     echo == dmesg; dmesg | grep -iE "ath10k|remoteproc0|q6v5|mpss|wlan|cfg80211|regulatory|pdr" | tail -40
     echo == tqftp; tail -30 /run/tqftp.log; echo == rmtfs; tail -15 /run/rmtfs.log
     ls /sys/class/net; chroot /mnt/t qrtr-lookup | head -40'
}

join() {
  python3 -c '
import sys
ssid, psk = (open(f, encoding="utf-8").read().rstrip("\r\n") for f in sys.argv[1:3])
if not 8 <= len(psk) <= 63 or "\n" in psk:
    sys.exit("password length is not valid for WPA")
print("ctrl_interface=/run/wpa\nnetwork={\n ssid=%s\n scan_ssid=1\n psk=\"%s\"\n key_mgmt=WPA-PSK WPA-PSK-SHA256\n ieee80211w=1\n}" % (ssid.encode().hex(), psk))
' "$SSID_FILE" "$PSK_FILE" | T 'umask 077; cat >/run/wpa.conf'
  # Prefer the tablet's own address from EFS (read-only, never printed).
  T 'mkdir -p /run/efs; e=$(readlink -f /dev/disk/by-partlabel/efs); m=
     if [ "$(cat /sys/class/block/$(basename $e)/ro)" = 1 ] && mount -t ext4 -o ro,noload $e /run/efs; then m=$(cat /run/efs/wifi/.mac.info 2>/dev/null | tr -d "\r\n "); umount /run/efs; fi
     ip link set wlan0 down
     if echo "$m" | grep -qiE "^([0-9a-f]{2}:){5}[0-9a-f]{2}$" && ip link set wlan0 address $m; then echo "own_mac=applied"; else echo "own_mac=unavailable"; fi
     ip link set wlan0 up; chroot /mnt/t iw reg reload'
  T 'chroot /mnt/t wpa_supplicant -B -i wlan0 -c /run/wpa.conf -f /run/wpa.log >/dev/null
     for i in $(seq 1 25); do chroot /mnt/t wpa_cli -p /run/wpa -i wlan0 status | grep -q "^wpa_state=COMPLETED" && break; sleep 1; done
     echo "assoc_wait_s=$i"; chroot /mnt/t wpa_cli -p /run/wpa -i wlan0 status | grep -E "^(wpa_state|key_mgmt|pairwise_cipher|freq)="
     grep -oE "reason=[0-9]+|status_code=[0-9]+|WRONG_KEY" /run/wpa.log | sort | uniq -c'
  T 'cat >/run/dhcp.sh; chmod 700 /run/dhcp.sh' <<'DHCP'
#!/bin/sh
[ "$1" = bound ] || exit 0
ip addr flush dev $interface
ip addr add $ip/${mask:-24} dev $interface
ip route replace default via ${router%% *} dev $interface
for d in $dns; do echo "nameserver $d"; done >/mnt/t/etc/resolv.conf
DHCP
  T 'busybox udhcpc -i wlan0 -n -q -t 6 -s /run/dhcp.sh >/run/dhcp.log 2>&1 && echo dhcp=ok || { echo dhcp=failed; tail -3 /run/dhcp.log; }'
  T "date -s '$(date -u '+%Y-%m-%d %H:%M:%S')' >/dev/null"
  T 'chroot /mnt/t curl -sS -o /dev/null -m 15 --interface wlan0 -w "https=%{http_code} tls_verify=%{ssl_verify_result} t=%{time_total}\n" https://archlinuxarm.org/
     chroot /mnt/t curl -sS -o /dev/null -m 20 --interface wlan0 -w "bytes=%{size_download} rate_Bps=%{speed_download}\n" "https://speed.cloudflare.com/__down?bytes=20000000"
     chroot /mnt/t iw dev wlan0 link | grep -E "signal|bitrate"; dmesg | grep -iE "ath10k|wlan0" | tail -8'
}

case ${1:-} in
  setup) MODS=$(mktemp -d); trap 'rm -rf "$MODS"' EXIT
         tar -C "$MODS" -xf $G/build/gate4-kernel/modules.tar; setup ;;
  audio|wifi|join) "$1" ;;
  *) echo "usage: $0 setup|audio|wifi|join" >&2; exit 2 ;;
esac 2>&1 | sed -E "$MASK" | tee -a $LOG/${1}.log
