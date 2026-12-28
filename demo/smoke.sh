#!/usr/bin/env bash
# Smoke test of the running demo: exporter scrapes MariaDB over TLS, every metric used by
# the dashboard and alerts exists, Prometheus loaded the rules and scrapes the target,
# Grafana provisioned the dashboard.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
# shellcheck disable=SC1091
source "$here/.env"
fail() { echo "FAIL: $*" >&2; exit 1; }

scrape="$(mktemp)"
trap 'rm -f "$scrape"' EXIT
for _ in $(seq 60); do
  curl -fsS http://127.0.0.1:9104/metrics >"$scrape" 2>/dev/null &&
    grep -qx 'mysql_up 1' "$scrape" && break
  sleep 2
done
grep -qx 'mysql_up 1' "$scrape" || { grep '^mysql_up' "$scrape" || true; fail "exporter cannot reach MariaDB"; }
echo "OK   mysql_up 1"

version="$(sed -n 's/^mysql_version_info{.*version="\([^"]*\)".*/\1/p' "$scrape")"
[[ "$version" == "${MARIADB_VERSION}"* ]] || fail "expected MariaDB ${MARIADB_VERSION}, exporter sees '${version}'"
echo "OK   version ${version}"

if grep -E '^mysql_exporter_collector_success\{.*\} 0' "$scrape"; then
  fail "a collector failed (missing privilege?)"
fi
ok_collectors="$(grep -cE '^mysql_exporter_collector_success\{.*\} 1$' "$scrape" || true)"
[[ "$ok_collectors" -ge 5 ]] || fail "expected at least 5 successful collectors, got ${ok_collectors}"
echo "OK   all collectors succeeded with the least-privilege account"

python3 "$here/../scripts/check_dashboards.py" --scrape "$scrape"

for _ in $(seq 30); do
  health="$(curl -fsS 'http://127.0.0.1:9090/api/v1/targets?state=active' |
    python3 -c 'import json,sys; print(",".join(t["health"] for t in json.load(sys.stdin)["data"]["activeTargets"]))')"
  [[ "$health" == "up" ]] && break
  sleep 2
done
[[ "$health" == "up" ]] || fail "Prometheus target health: '${health}'"
rules="$(curl -fsS http://127.0.0.1:9090/api/v1/rules |
  python3 -c 'import json,sys; print(sum(len(g["rules"]) for g in json.load(sys.stdin)["data"]["groups"]))')"
[[ "$rules" -eq 7 ]] || fail "expected 7 alert rules loaded, got ${rules}"
echo "OK   Prometheus scrapes the exporter and loaded ${rules} rules"

value="$(curl -fsS 'http://127.0.0.1:9090/api/v1/query' --data-urlencode 'query=mysql_up{instance="demo-mariadb"}' |
  python3 -c 'import json,sys; r=json.load(sys.stdin)["data"]["result"]; print(r[0]["value"][1] if r else "none")')"
[[ "$value" == "1" ]] || fail "Prometheus has mysql_up=${value}"

title="$(curl -fsS -u "admin:${GRAFANA_ADMIN_PASSWORD}" http://127.0.0.1:3000/api/dashboards/uid/vdb-mariadb-overview |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["dashboard"]["title"])')"
[[ "$title" == "vDB MariaDB overview" ]] || fail "Grafana dashboard not provisioned"
echo "OK   Grafana provisioned '${title}'"
