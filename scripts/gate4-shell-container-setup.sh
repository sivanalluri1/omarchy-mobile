set -e
pacman-key --init >/dev/null 2>&1; pacman-key --populate archlinuxarm >/dev/null 2>&1
cp /w/keys/omarchy.gpg /w/keys/omarchy-trusted /w/keys/omarchy-revoked /w/keys/omamobile* /usr/share/pacman/keyrings/
pacman-key --populate omarchy omamobile 2>&1 | tail -2
sed 's/@OMARCHY_CHANNEL@/stable/; s#^Include = /etc/pacman.d/omamobile-mirrorlist#Server = https://pkgs.omamobile.org/stable/$arch#; s/^CheckSpace/DisableSandbox/' /src/rootfs/pacman.conf >/etc/pacman.conf
pacman -Rdd --noconfirm linux-aarch64 linux-firmware >/dev/null 2>&1 || true
pacman -Syu --noconfirm --needed arch-install-scripts squashfs-tools e2fsprogs base-devel >/tmp/up.log 2>&1 || { tail -20 /tmp/up.log; exit 1; }
rm -rf /var/cache/pacman/pkg/*; pacman -Q pacman squashfs-tools
