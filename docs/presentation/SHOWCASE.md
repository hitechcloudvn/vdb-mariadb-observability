<p align="center"><img src="images/banner-en.png" alt="Monitoring kit for vDB MariaDB"></p>

# Monitoring kit for vDB MariaDB: showcase

**English** · [Tiếng Việt](SHOWCASE.vi.md) · [Back to README](../../README.md)

Exporter account, seven tested Prometheus alerts and a Grafana dashboard for MariaDB.

Download: [PowerPoint](vdb-mariadb-observability-en.pptx) · [PDF](vdb-mariadb-observability-en.pdf)

## Know before your users call

| Before | With this project |
| --- | --- |
| The exporter logs in with the admin account | Its own account: monitoring privileges only, REQUIRE SSL, three connections |
| Alerts are written once and never tried | Every alert has a promtool unit test, run in CI |
| Building a dashboard takes an afternoon | Import one JSON file and choose the data source |

## What is in the kit

<img src="images/features-en.png" alt="Dashboard; Seven alerts; Restricted account; Verified TLS; Tested rules; Local demo">

## Screenshots

**vDB MariaDB overview dashboard, local demo with light load**

<img src="../../docs/presentation/images/shot-grafana.png" alt="vDB MariaDB overview dashboard, local demo with light load">

**The seven alert rules loaded in Prometheus**

<img src="../../docs/presentation/images/shot-alerts.png" alt="The seven alert rules loaded in Prometheus">

## How a metric becomes an alert

<img src="images/flow-en.png" alt="MariaDB → Exporter → Prometheus → Grafana">

## Files you will use

| Part | What it does |
| --- | --- |
| sql/exporter-user.sql | Creates the exporter account |
| exporter/ | my.cnf with TLS settings and suggested flags |
| prometheus/ | Alert rules and their unit tests |
| grafana/ | Dashboard JSON and provisioning files |
| demo/ | Docker Compose demo and smoke test |
| scripts/check_dashboards.py | Checks dashboard structure and the metrics it uses |

## Connect it to your service

1. Run sql/exporter-user.sql with your admin account
2. Install mysqld_exporter 0.21 or later on a host that can reach the database
3. Add the Prometheus target and rules, then import the dashboard

```bash
# local demo: MariaDB, exporter, Prometheus, Grafana
demo/gen-certs.sh
cp demo/.env.example demo/.env     # set passwords
docker compose -f demo/compose.yaml up -d --wait
demo/smoke.sh

# Grafana     http://127.0.0.1:3000
# Prometheus  http://127.0.0.1:9090
```

## Before you rely on it

- **Thresholds are starting points.** 80 % connections, 30 s lag, 1 slow query per second. Tune them for each service
- **Database side only.** Host CPU, RAM and disk are not collected, only what MariaDB reports
- **Keep the exporter private.** It listens on 127.0.0.1 by default. Do not put it on a public address

## Deck preview

[<img src="images/deck-en.png" alt="Deck preview">](vdb-mariadb-observability-en.pdf)
