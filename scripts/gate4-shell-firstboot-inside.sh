#!/bin/bash
# Runs Omamobile's own first boot inside the prepared RAM root, offline.
set -euo pipefail
T=${1:-/t}
[ -f $T/etc/omamobile/firstboot.conf ]
systemd-id128 new >/etc/machine-id
SYSTEMD_NSPAWN_UNIFIED_HIERARCHY=1 timeout 420 systemd-nspawn -q -D $T --boot --private-network --register=no --keep-unit --console=pipe \
  systemd.mask=sddm.service systemd.mask=rmtfs.service systemd.mask=tqftpserv.service systemd.mask=omamobile-gta4xlveu-storage-guard.service systemd.mask=omamobile-gta4xlveu-usb.service systemd.mask=omamobile-gta4xlveu-boot-ok.service systemd.unit=multi-user.target \
  'systemd.run=/bin/sh -c "systemctl start omamobile-firstboot; :"' systemd.run_success_action=poweroff >/w/logs/nspawn.log 2>&1 || echo "nspawn rc=$?"
cat $T/var/log/omamobile/firstboot.log
ls -l $T/etc/omamobile/ $T/etc/sddm.conf.d; grep tablet $T/etc/passwd
