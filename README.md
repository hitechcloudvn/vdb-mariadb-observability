<p align="center"><img src="docs/presentation/images/banner-en.png" alt="Monitoring kit for vDB MariaDB: Exporter account, seven tested Prometheus alerts and a Grafana dashboard for MariaDB"></p>

# Monitoring kit for vDB MariaDB

**English** · [Tiếng Việt](README.vi.md)

Files you can load into an existing Prometheus and Grafana to watch HiTechCloud vDB MariaDB or any other MariaDB server. The kit is built on [prometheus/mysqld_exporter](https://github.com/prometheus/mysqld_exporter): a restricted database account, exporter settings with TLS verification, alert rules with unit tests, and a dashboard. A Docker Compose demo starts everything on your machine.

> Independent project by HiTechCloud. Not an official product of, and not endorsed by, the MariaDB Foundation or MariaDB plc. MariaDB is a trademark of MariaDB plc / MariaDB Foundation.

**Showcase**: [features, flow, components](docs/presentation/SHOWCASE.md) · **Overview deck**: [PowerPoint](docs/presentation/vdb-mariadb-observability-en.pptx), [PDF](docs/presentation/vdb-mariadb-observability-en.pdf)

<p align="center"><img src="docs/presentation/images/features-en.png" alt="What is in the kit: Dashboard; Seven alerts; Restricted account; Verified TLS; Tested rules; Local demo"></p>

<p align="center">
<img src="docs/presentation/images/shot-grafana.png" width="49%" alt="vDB MariaDB overview dashboard, local demo with light load">
<img src="docs/presentation/images/shot-alerts.png" width="49%" alt="The seven alert rules loaded in Prometheus">
</p>

## How it works

<p align="center"><img src="docs/presentation/images/flow-en.png" alt="MariaDB → Exporter → Prometheus → Grafana"></p>

## Contents

| Path | What |
|---|---|
| `sql/exporter-user.sql` | least-privilege exporter account: `PROCESS`, `BINLOG MONITOR`, `SLAVE MONITOR`, `REQUIRE SSL`, 3 connections, no data access |
| `exporter/my.cnf.example`, `exporter/flags.txt` | exporter config with TLS verification against your service CA |
| `prometheus/alerts.yml` | alert rules: down, connections near max, replica lag / stopped, slow query rate, aborted connects, InnoDB buffer pool hit ratio |
| `prometheus/alerts.test.yml` | `promtool test rules` unit tests for every alert |
| `grafana/dashboards/vdb-mariadb-overview.json` | dashboard (datasource and instance variables) + provisioning files |
| `demo/` | Docker Compose demo: MariaDB (TLS only) → exporter → Prometheus → Grafana |

## Use with vDB MariaDB

1. Run `sql/exporter-user.sql` (replace `<exporter-password>`) with your admin account.
2. On a host that can reach the database (same region; the database allow-list must
   include it), install mysqld_exporter v0.21+ and write `/etc/mysqld_exporter/my.cnf`
   from `exporter/my.cnf.example` with your host, password and the CA from the customer
   portal (https://my.hitechcloud.vn). Use the flags in `exporter/flags.txt`.
3. Add the exporter as a Prometheus target and load `prometheus/alerts.yml`.
4. Import `grafana/dashboards/vdb-mariadb-overview.json` in Grafana (choose your Prometheus
   data source) or use `grafana/provisioning/`.

Thresholds (80 % of `max_connections`, 30 s lag, 1 slow query/s, 1 aborted connect/s,
95 % hit ratio) are starting points: tune them per service. The exporter listens on
`127.0.0.1:9104` in the suggested flags; put it behind your Prometheus network, never on a
public address.

## Demo

```sh
demo/gen-certs.sh && cp demo/.env.example demo/.env   # set passwords, MARIADB_VERSION=10.11|11.4|11.8
docker compose -f demo/compose.yaml up -d --wait
demo/smoke.sh
```

Grafana: http://127.0.0.1:3000 (admin / `GRAFANA_ADMIN_PASSWORD`), Prometheus:
http://127.0.0.1:9090. Stop with `docker compose -f demo/compose.yaml down -v`.

## CI

[![CI](https://github.com/hitechcloudvn/vdb-mariadb-observability/actions/workflows/ci.yml/badge.svg)](https://github.com/hitechcloudvn/vdb-mariadb-observability/actions/workflows/ci.yml)

* `promtool check rules`, `promtool test rules`, `promtool check config`
* `scripts/check_dashboards.py`: valid JSON, unique panel ids, grid, `$datasource` and
  `$instance` used everywhere
* demo stack on MariaDB 10.11, 11.4 and 11.8: the exporter scrapes over verified TLS with the
  least-privilege account, all collectors succeed, every metric used by the dashboard and
  alerts is exported (replica metrics excepted), Prometheus loads the 7 rules and the
  target is up, Grafana provisions the dashboard

## License

Apache-2.0, see [LICENSE](LICENSE). mysqld_exporter, Prometheus and Grafana are used as
upstream container images and are not vendored.

## Project documents

[License](LICENSE) · [Notices](NOTICE) · [Security policy](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Support](SUPPORT.md) · [Changelog](CHANGELOG.md)
