#!/bin/bash
# Finishes the RAM trial root in /t: device packages, modules, firmware, USB
# recovery link, then Omamobile's own first boot in a container (no network).
set -euo pipefail
T=/t
[ ! -e $T/.p613-finished ] || { echo 'already finished' >&2; exit 1; }
pacman -r $T --config /etc/pacman.conf --noconfirm -U /o/*.pkg.tar.* >/w/logs/devpkgs-install.log 2>&1 || { tail -20 /w/logs/devpkgs-install.log; exit 1; }
KR=7.3.3-gta4xlve
tar -xf /k/modules.tar -C /tmp; mkdir -p $T/usr/lib/modules; cp -a --no-preserve=ownership /tmp/lib/modules/$KR $T/usr/lib/modules/
depmod -b $T -a $KR
cp -r --no-preserve=ownership /fw/qcom /fw/ath10k $T/usr/lib/firmware/
find $T/usr/lib/firmware/qcom $T/usr/lib/firmware/ath10k -type f -exec chmod 644 {} +
install -Dm644 /dev/stdin $T/etc/modules-load.d/p613.conf <<<'overlay'
# USB recovery link: fixed address, and a lease for the computer
install -Dm644 /dev/stdin $T/etc/systemd/network/10-p613-usb.network <<'N'
[Match]
Name=usb0
[Network]
Address=192.168.77.1/24
DHCPServer=yes
LinkLocalAddressing=no
[DHCPServer]
EmitDNS=no
EmitRouter=no
[Link]
RequiredForOnline=no
N
install -m600 /hostkey $T/etc/ssh/ssh_host_ed25519_key; install -m644 /hostkey.pub $T/etc/ssh/ssh_host_ed25519_key.pub
install -Dm600 /dev/stdin $T/etc/ssh/sshd_config.d/10-p613.conf <<'N'
HostKey /etc/ssh/ssh_host_ed25519_key
PermitRootLogin prohibit-password
PasswordAuthentication no
KbdInteractiveAuthentication no
N
systemctl --root=$T enable tqftpserv.service rmtfs.service omamobile-firstboot.service >/dev/null 2>&1
systemctl --root=$T mask systemd-networkd-wait-online.service NetworkManager-wait-online.service systemd-growfs-root.service systemd-repart.service systemd-firstboot.service systemd-homed-firstboot.service >/dev/null 2>&1
printf 'LANG=C.UTF-8\n' >$T/etc/locale.conf; : >$T/etc/fstab; rm -f $T/etc/machine-id; systemd-id128 new >$T/etc/machine-id
install -Dm600 /firstboot.conf $T/etc/omamobile/firstboot.conf
touch $T/.p613-finished
