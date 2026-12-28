#!/usr/bin/env bash
# Generate a local CA and a server certificate for the demo MariaDB container.
# usage: demo/gen-certs.sh [certs-dir]     (default: demo/certs; existing files are kept)
# The certificates are for development only; never use them in production.
set -euo pipefail

dir="${1:-$(dirname "$0")/certs}"
days=825
names=(localhost mariadb)
mkdir -p "$dir"
cd "$dir"

if [[ -f ca.pem && -f server.pem ]]; then
  echo "certificates already exist in $dir (delete them to regenerate)"
  exit 0
fi

san="IP:127.0.0.1"
for n in "${names[@]}"; do
  san+=",DNS:${n}"
done

openssl req -x509 -newkey rsa:3072 -nodes -days "$days" -subj "/CN=vdb-dev-ca" \
  -keyout ca-key.pem -out ca.pem 2>/dev/null
openssl req -newkey rsa:3072 -nodes -subj "/CN=localhost" \
  -keyout server-key.pem -out server.csr 2>/dev/null
printf 'subjectAltName=%s\nextendedKeyUsage=serverAuth\n' "$san" >server.ext
openssl x509 -req -in server.csr -CA ca.pem -CAkey ca-key.pem -CAcreateserial \
  -days "$days" -extfile server.ext -out server.pem 2>/dev/null
rm -f server.csr server.ext ca.srl
# The server runs as uid 999 inside the container; keys must be readable by it.
chmod 644 ca.pem server.pem
chmod 640 server-key.pem ca-key.pem
if [[ "$(id -u)" -eq 0 ]]; then
  chown 999:999 server-key.pem
else
  chmod 644 server-key.pem
fi
echo "certificates written to $(pwd)"
