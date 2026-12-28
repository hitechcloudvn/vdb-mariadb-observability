#!/bin/bash
# Create the exporter account from ../sql/exporter-user.sql (the file users run on vDB).
set -euo pipefail
: "${EXPORTER_PASSWORD:?}"
sed "s/<exporter-password>/${EXPORTER_PASSWORD}/" /sql/exporter-user.sql |
  mariadb --protocol=socket -uroot -p"${MARIADB_ROOT_PASSWORD}"
