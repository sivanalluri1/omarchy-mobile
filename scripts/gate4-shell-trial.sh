#!/bin/bash
# Attended RAM-only Omamobile shell trial. Run against the mainline diagnostic
# boot; nothing is written to tablet storage. The recovery deadline (default
# 900 s) returns the tablet to Lineage Recovery. It does not survive the root
# switch, so the image starts its own 900 s one.
# Optional: SSID_FILE and PSK_FILE; the values go over stdin into tablet RAM.
set -euo pipefail
G=/Volumes/OmarchyGate2 W=/Volumes/OmarchyGate2/build/gate4-shell-root K=/Volumes/OmarchyGate2/private/recovery-keys
T() { ssh -F $K/ssh_config -o ConnectTimeout=5 p613-mainline "$@"; }
N() { ssh -F $K/ssh_config_shell -o ConnectTimeout=3 p613-shell "$@"; }
sha() { shasum -a 256 | cut -d' ' -f1; }

echo '== deadline and storage'
T 'mkdir -p /run/p613; cat >/run/p613/@deadline; chmod 700 /run/p613/@deadline' <$W/deadline
[[ $(T sha256sum /run/p613/@deadline | cut -d' ' -f1) == $(sha <$W/deadline) ]]
T "PATH=/run/p613:\$PATH; @deadline ${DEADLINE:-900}; sleep 1; ps | grep '[@]deadline'"
T 'mkdir -p /dev/disk/by-partlabel; for u in /sys/class/block/sd*/uevent; do n=$(sed -n "s/^PARTNAME=//p" $u); [ -z "$n" ] || ln -sf /dev/$(basename $(dirname $u)) /dev/disk/by-partlabel/$n; done
   n=0; w=0; for r in /sys/class/block/sd*/ro; do n=$((n+1)); [ "$(cat $r)" = 1 ] || w=$((w+1)); done; echo "ufs_nodes=$n writable=$w"; [ $n -gt 0 ] && [ $w = 0 ]
   echo "boot $(sha256sum /dev/disk/by-partlabel/boot | cut -d" " -f1)"'
T "date -s '$(date -u '+%Y-%m-%d %H:%M:%S')' >/dev/null"

echo '== image'
T 'mkdir -p /mnt/img && mount -t tmpfs -o size=1500M tmpfs /mnt/img && mkdir /mnt/img/lower /mnt/img/rw && mount -t tmpfs -o size=1200M tmpfs /mnt/img/rw && mkdir /mnt/img/rw/upper /mnt/img/rw/work'
time T 'cat >/mnt/img/shell.squashfs' <$W/shell.squashfs
[[ $(T sha256sum /mnt/img/shell.squashfs | cut -d' ' -f1) == $(cut -d' ' -f1 $W/shell.squashfs.sha256) ]]
T 'mount -t squashfs -o ro,loop /mnt/img/shell.squashfs /mnt/img/lower && mkdir -p /lib/modules && ln -sfn /mnt/img/lower/usr/lib/modules/$(uname -r) /lib/modules/$(uname -r)
   modprobe overlay && mkdir -p /run/nextroot && mount -t overlay -o lowerdir=/mnt/img/lower,upperdir=/mnt/img/rw/upper,workdir=/mnt/img/rw/work overlay /run/nextroot
   head -2 /run/nextroot/etc/os-release; free -m | head -2'

if [[ -n ${SSID_FILE:-} ]]; then
  echo '== Wi-Fi profile'
  # Own address from EFS, mounted read-only; never printed.
  T 'umask 077; mkdir -p /run/efs; e=$(readlink -f /dev/disk/by-partlabel/efs); mount -t ext4 -o ro,noload $e /run/efs && tr -d "\r\n " </run/efs/wifi/.mac.info >/run/p613/mac; umount /run/efs
     f=/run/nextroot/etc/NetworkManager/system-connections/trial.nmconnection; mkdir -p ${f%/*}; cat >$f
     m=$(cat /run/p613/mac); rm /run/p613/mac; echo "$m" | grep -qiE "^([0-9a-f]{2}:){5}[0-9a-f]{2}$" && sed -i "s/^mode=.*/&\ncloned-mac-address=$m/" $f && echo own_mac=set' < <(python3 -c '
import sys
ssid, psk = (open(f, encoding="utf-8").read().rstrip("\r\n").replace("\\", "\\\\") for f in sys.argv[1:3])
print("[connection]\nid=trial\ntype=wifi\nautoconnect=true\n[wifi]\nmode=infrastructure\nssid=%s\n[wifi-security]\nkey-mgmt=wpa-psk\npsk=%s\n[ipv4]\nmethod=auto\n[ipv6]\nmethod=auto" % (ssid, psk))' "$SSID_FILE" "$PSK_FILE")
fi

echo '== switch'
T 'sync; (sleep 1; systemctl --force soft-reboot >/run/p613/switch.log 2>&1) >/dev/null 2>&1 </dev/null &' || true
for i in $(seq 1 60); do sleep 1; N true 2>/dev/null && { echo "shell root up after ${i} tries"; break; }; done
N 'uname -r; systemctl is-system-running; pgrep -a deadline; n=0; w=0; for r in /sys/class/block/sd*/ro; do n=$((n+1)); [ "$(cat $r)" = 1 ] || w=$((w+1)); done; echo "ufs_nodes=$n writable=$w"; systemctl is-active p613-storage-guard p613-deadline sddm; systemctl --failed --no-legend'
