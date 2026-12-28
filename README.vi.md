> [English](README.md) | **Tiếng Việt**

# vdb-mariadb-observability

[![CI](https://github.com/hitechcloudvn/vdb-mariadb-observability/actions/workflows/ci.yml/badge.svg)](https://github.com/hitechcloudvn/vdb-mariadb-observability/actions/workflows/ci.yml)

> Dự án độc lập của HiTechCloud. Không phải sản phẩm chính thức của, và không được MariaDB
> Foundation hay MariaDB plc bảo trợ. MariaDB là nhãn hiệu của MariaDB plc / MariaDB Foundation.

Bộ giám sát cho HiTechCloud vDB MariaDB (11.8 LTS, 11.4 LTS, 10.11 LTS) hoặc bất kỳ máy chủ
MariaDB nào, dựa trên [prometheus/mysqld_exporter](https://github.com/prometheus/mysqld_exporter):

| Đường dẫn | Nội dung |
|---|---|
| `sql/exporter-user.sql` | tài khoản exporter quyền tối thiểu: `PROCESS`, `BINLOG MONITOR`, `SLAVE MONITOR`, `REQUIRE SSL`, 3 kết nối, không đọc dữ liệu |
| `exporter/my.cnf.example`, `exporter/flags.txt` | cấu hình exporter, xác minh TLS bằng CA của dịch vụ |
| `prometheus/alerts.yml` | luật cảnh báo: mất kết nối, kết nối gần `max_connections`, replica trễ / dừng, nhiều slow query, nhiều kết nối bị từ chối, tỉ lệ trúng buffer pool InnoDB thấp |
| `prometheus/alerts.test.yml` | unit test `promtool test rules` cho từng cảnh báo |
| `grafana/dashboards/vdb-mariadb-overview.json` | dashboard (biến datasource và instance) + file provisioning |
| `demo/` | demo Docker Compose: MariaDB (chỉ TLS) → exporter → Prometheus → Grafana |

## Dùng với vDB MariaDB

1. Chạy `sql/exporter-user.sql` (thay `<exporter-password>`) bằng tài khoản quản trị của bạn.
2. Trên một máy kết nối được tới cơ sở dữ liệu (cùng region; danh sách IP cho phép của cơ
   sở dữ liệu phải có máy này), cài mysqld_exporter v0.21+ và tạo
   `/etc/mysqld_exporter/my.cnf` từ `exporter/my.cnf.example` với host, mật khẩu và CA lấy
   trong cổng khách hàng (https://my.hitechcloud.vn). Dùng các flag trong
   `exporter/flags.txt`.
3. Thêm exporter làm target của Prometheus và nạp `prometheus/alerts.yml`.
4. Import `grafana/dashboards/vdb-mariadb-overview.json` vào Grafana (chọn data source
   Prometheus) hoặc dùng `grafana/provisioning/`.

Các ngưỡng (80 % `max_connections`, trễ 30 s, 1 slow query/s, 1 kết nối bị từ chối/s, tỉ lệ
trúng 95 %) chỉ là điểm khởi đầu: hãy chỉnh theo từng dịch vụ. Với các flag gợi ý, exporter
nghe ở `127.0.0.1:9104`; đặt nó trong mạng của Prometheus, không bao giờ mở ra địa chỉ công
khai.

## Demo

```sh
demo/gen-certs.sh && cp demo/.env.example demo/.env   # đặt mật khẩu, MARIADB_VERSION=10.11|11.4|11.8
docker compose -f demo/compose.yaml up -d --wait
demo/smoke.sh
```

Grafana: http://127.0.0.1:3000 (admin / `GRAFANA_ADMIN_PASSWORD`), Prometheus:
http://127.0.0.1:9090. Dừng bằng `docker compose -f demo/compose.yaml down -v`.

## CI

* `promtool check rules`, `promtool test rules`, `promtool check config`
* `scripts/check_dashboards.py`: JSON hợp lệ, id panel không trùng, lưới, mọi truy vấn dùng
  `$datasource` và `$instance`
* chạy demo trên MariaDB 10.11, 11.4 và 11.8: exporter đọc số liệu qua TLS có xác minh bằng
  tài khoản quyền tối thiểu, mọi collector thành công, mọi metric mà dashboard và cảnh báo
  dùng đều có (trừ metric replica), Prometheus nạp đủ 7 luật và target ở trạng thái up,
  Grafana nạp dashboard

## Giấy phép

Apache-2.0 — xem [LICENSE](LICENSE). mysqld_exporter, Prometheus và Grafana được dùng dưới
dạng image container gốc, không đóng gói mã nguồn kèm theo.
