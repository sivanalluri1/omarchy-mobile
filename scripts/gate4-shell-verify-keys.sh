set -e
apt-get update -qq; apt-get install -y -qq --no-install-recommends gnupg dirmngr curl ca-certificates libarchive-tools >/dev/null 2>&1
export ALARM_CACHE=/w/cache; . /src/tools/lib/alarm.sh
curl -fsSL -o $ALARM_TARBALL.md5 $ALARM_URL.md5; curl -fsSL -o $ALARM_TARBALL.sig $ALARM_URL.sig
docker(){ :; }; command -v docker >/dev/null
alarm_fetch && echo tarball-signature-ok
d=$(alarm_omarchy_keyring); echo "keyring $d $(cat $d/VERSION)"; cp $d/omarchy* /src/packages/omamobile-keyring/omamobile{.gpg,-trusted,-revoked} /w/keys/
