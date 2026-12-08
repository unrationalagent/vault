#!/bin/sh
# Install the vault front end, helpers and the sudoers rule.
#     sudo sh /home/gor/vault-setup/install.sh
set -eu

SRC=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

[ "$(id -u)" -eq 0 ] || { echo "run this with sudo" >&2; exit 1; }

for f in vault vault-tty vault-open vault-lock vault-status vault-resume; do
    install -o root -g root -m 0755 "$SRC/$f" "/usr/local/bin/$f"
done

# The NOPASSWD rule MUST be parsed after /etc/sudoers.d/wheel: sudo applies
# the LAST matching entry, and the wheel entry (ALL, password required) would
# otherwise override it. Hence zz-vault, and removal of the old filename.
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
install -o root -g root -m 0440 "$SRC/sudoers-vault" "$tmp"
if ! visudo -cf "$tmp" >/dev/null; then
    echo "sudoers syntax check failed - nothing installed" >&2
    exit 1
fi
rm -f /etc/sudoers.d/vault
install -o root -g root -m 0440 "$tmp" /etc/sudoers.d/zz-vault

echo "installed:"
ls -l /usr/local/bin/vault /usr/local/bin/vault-tty \
      /usr/local/bin/vault-open /usr/local/bin/vault-lock \
      /usr/local/bin/vault-status /usr/local/bin/vault-resume \
      /etc/sudoers.d/zz-vault
echo
echo "now verify as yourself (must NOT ask for a password):"
echo "    sudo -n /usr/local/bin/vault-status"
