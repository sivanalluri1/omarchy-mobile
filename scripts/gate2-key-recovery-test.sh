#!/bin/bash
# Offline loopback-only authentication test in a network-none disposable container.
set -euo pipefail
root=/work/ram-chain-root-provisioned-v4
mkdir -p /root/.ssh
pub=$(grep '^ssh-ed25519 ' /keys/host-public-and-fingerprint.txt)
printf '[127.0.0.1]:2222 %s\n' "$pub" >/root/.ssh/known_hosts
chmod 600 /root/.ssh/known_hosts
cp /keys/client_ed25519 /tmp/client-openssh
chmod 600 /tmp/client-openssh
mknod "$root/dev/urandom" c 1 9
chroot "$root" /usr/sbin/dropbear -F -E -s -j -k -p 127.0.0.1:2222 -P /run/dropbear-auth-test.pid -r /etc/dropbear/dropbear_ed25519_host_key >/export/key-auth-server.log 2>&1 &
server=$!
cleanup() {
    kill "$server" 2>/dev/null || true
    wait "$server" 2>/dev/null || true
    rm -f "$root/dev/urandom" "$root/run/dropbear-auth-test.pid"
}
trap cleanup EXIT
sleep 1
timeout 15 ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/root/.ssh/known_hosts -o IdentitiesOnly=yes -T -p 2222 -i /tmp/client-openssh root@127.0.0.1 'printf P613_PINNED_KEY_AUTH_PASS' </dev/null >/export/key-auth-result.txt 2>/export/key-auth-client.log
grep -q P613_PINNED_KEY_AUTH_PASS /export/key-auth-result.txt
ssh-keygen -q -t ed25519 -N '' -f /tmp/wrong-client
set +e
timeout 10 ssh -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=/root/.ssh/known_hosts -o IdentitiesOnly=yes -T -p 2222 -i /tmp/wrong-client root@127.0.0.1 true </dev/null >/export/wrong-key-result.txt 2>/export/wrong-key-client.log
code=$?
set -e
[ "$code" != 0 ] && [ "$code" != 124 ]
printf '{"pinned_host_key":true,"correct_client_key_accepted":true,"wrong_client_key_rejected":true,"password_authentication_disabled":true,"scope":"disposable loopback fixture; actual USB untested"}\n' >/export/key-auth-validation.json
