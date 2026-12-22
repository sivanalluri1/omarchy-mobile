#!/bin/sh
# Send over pinned USB SSH to the minimal RAM root. No disk writes or charge control.
set -eu
[ "$(uname -r)" = 7.3.3-gta4xlve ]
[ "$(cat /proc/1/comm)" = systemd ]
finish() {
    trap - EXIT
    echo 'TEMPERATURE_TEST_RETURNING_TO_RECOVERY'
    systemctl reboot --reboot-argument=recovery
}
trap finish EXIT
echo '=== IDENTITY ==='
uname -a
cat /proc/uptime
echo '=== SERVICES ==='
for unit in p613-diagnostic.target p613-storage-guard.service p613-recovery.service systemd-udevd.service; do
    printf '%s ' "$unit"
    systemctl is-active "$unit"
done
cat /run/p613-storage-guard
echo '=== BLOCK_GUARD ==='
for b in /sys/class/block/*; do
    n=${b##*/}
    case "$n" in loop*|ram*|zram*) continue;; esac
    ro=$(blockdev --getro "/dev/$n")
    printf '%s ro=%s\n' "$n" "$ro"
    [ "$ro" = 1 ]
done
echo '=== MOUNTS ==='
cat /proc/mounts
raw_path=''
for f in /sys/bus/iio/devices/iio:device*/*battery_thermistor*raw; do
    [ -f "$f" ] && raw_path=$f && break
done
[ -n "$raw_path" ]
gauge_path=''
for d in /sys/class/hwmon/hwmon*; do
    if [ "$(cat "$d/name")" = sm5714_gauge_sensor ]; then
        gauge_path=$d
        break
    fi
done
[ -n "$gauge_path" ]
printf 'adc_path=%s\n' "$raw_path"
printf 'gauge_label='
cat "$gauge_path/temp1_label"
echo '=== PAIRED_SAMPLES ==='
for i in $(seq 1 20); do
    battery=$(cat /sys/class/power_supply/sm5714_fg/temp)
    adc=$(cat "$raw_path")
    gauge=$(cat "$gauge_path/temp1_input")
    printf '%s battery_deci_c=%s adc=%s gauge_milli_c=%s\n' "$i" "$battery" "$adc" "$gauge"
    sleep 1
done
echo '=== CRITICAL_HASHES ==='
for b in /sys/class/block/*; do
    [ -f "$b/uevent" ] || continue
    p=$(sed -n 's/^PARTNAME=//p' "$b/uevent")
    case "$p" in
        boot|dtbo|recovery|vbmeta|vbmeta_system)
            printf '%s ' "$p"
            sha256sum "/dev/${b##*/}"
            ;;
    esac
done
echo '=== DMESG ==='
dmesg
echo 'TEMPERATURE_COLLECTION_COMPLETE'
