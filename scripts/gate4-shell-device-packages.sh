set -e
useradd -m b; echo 'b ALL=(root) NOPASSWD: ALL' >/etc/sudoers.d/b; sed -i 's/^#\?OPTIONS=.*/OPTIONS=(strip !debug)/' /etc/makepkg.conf
pacman -S --noconfirm --needed meson ninja systemd-libs which >/dev/null 2>&1
mk(){ cp -r $1 /home/b/$2; chown -R b /home/b/$2; ( cd /home/b/$2; sudo -u b makepkg -f $3 --noconfirm >/tmp/$2.log 2>&1 || { tail -25 /tmp/$2.log; exit 1; } ); cp /home/b/$2/*.pkg.tar.* /o/; }
mk /src/packages/qrtr qrtr; pacman -U --noconfirm /o/qrtr-*.pkg.tar.* >/dev/null
mk /src/packages/rmtfs rmtfs; mk /src/packages/tqftpserv tqftpserv
mk /dev-pkg/omamobile-device-gta4xlveu dev -d
ls /o
