#!/bin/sh
# Run on the TOS NAS as root (Docker must be running), after Wealthfolio is
# installed and before the first start.
# Usage: sudo sh scripts/prepare-config.sh [/Volume1]
# Writes data/secret.key (random master key) and data/admin_password.txt (random
# password, read it then delete it), then prints the WF_AUTH_PASSWORD_HASH line to
# paste into the installed docker-compose.yml. Never overwrites an existing key.
set -eu

VOL="${1:-/Volume1}"
BASE="${VOL}/DockerAppData/wealthfolio"
DATA="${BASE}/data"
HASH_IMAGE="${HASH_IMAGE:-authelia/authelia:4.39.28}"

install -d -o 1000 -g 1000 -m 750 "${DATA}"

rand() { head -c 96 /dev/urandom | base64 | tr -d '/+=\n' | head -c "$1"; }

if [ -f "${DATA}/secret.key" ]; then
  echo "secret.key already exists; left unchanged: ${DATA}/secret.key"
  echo "To set a new password, generate an Argon2id hash yourself and edit WF_AUTH_PASSWORD_HASH."
  exit 0
fi

head -c 32 /dev/urandom | base64 > "${DATA}/secret.key"
chown 1000:1000 "${DATA}/secret.key"; chmod 600 "${DATA}/secret.key"

PASS="$(rand 20)"
if command -v argon2 >/dev/null 2>&1; then
  SALT="$(rand 16)"
  HASH="$(printf '%s' "${PASS}" | argon2 "${SALT}" -id -t 3 -m 16 -p 4 -l 32 -e)"
else
  # Docker Hub image used only to compute an Argon2id hash (needs network access).
  HASH="$(docker run --rm "${HASH_IMAGE}" authelia crypto hash generate argon2 --password "${PASS}" | sed -n 's/^Digest: //p')"
fi
[ -n "${HASH}" ] || { echo "could not compute the Argon2id hash" >&2; exit 1; }

printf '%s\n' "${PASS}" > "${DATA}/admin_password.txt"
chown 1000:1000 "${DATA}/admin_password.txt"; chmod 600 "${DATA}/admin_password.txt"

echo "created ${DATA}/secret.key and ${DATA}/admin_password.txt (read the password, then delete the file)"
echo
echo "Paste this line in the installed docker-compose.yml, replacing 'WF_AUTH_PASSWORD_HASH=':"
echo "      - WF_AUTH_PASSWORD_HASH=$(printf '%s' "${HASH}" | sed 's/\$/$$/g')"
echo "Then set WF_CORS_ALLOW_ORIGINS to your browser address and start Wealthfolio."
