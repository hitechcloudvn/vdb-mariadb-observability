<p align="center"><img src="images/banner-vi.png" alt="Bộ giám sát cho vDB MariaDB"></p>

# Showcase: Bộ giám sát cho vDB MariaDB

[English](SHOWCASE.md) · **Tiếng Việt** · [Về README](../../README.vi.md)

Tài khoản exporter, bảy cảnh báo Prometheus đã kiểm thử và dashboard Grafana cho MariaDB.

Tải về: [PowerPoint](vdb-mariadb-observability-vi.pptx) · [PDF](vdb-mariadb-observability-vi.pdf)

## Biết trước khi người dùng gọi điện

| Trước đây | Với dự án này |
| --- | --- |
| Exporter đăng nhập bằng tài khoản admin | Tài khoản riêng: chỉ quyền giám sát, REQUIRE SSL, tối đa ba kết nối |
| Cảnh báo viết xong rồi không ai thử | Cảnh báo nào cũng có unit test promtool, chạy trong CI |
| Tự dựng dashboard mất cả buổi | Nhập một tệp JSON rồi chọn nguồn dữ liệu |

## Bộ này gồm những gì

<img src="images/features-vi.png" alt="Dashboard; Bảy cảnh báo; Tài khoản giới hạn; Xác minh TLS; Luật có kiểm thử; Demo trên máy">

## Hình ảnh thực tế

**Dashboard tổng quan vDB MariaDB, demo cục bộ với tải nhẹ**

<img src="../../docs/presentation/images/shot-grafana.png" alt="Dashboard tổng quan vDB MariaDB, demo cục bộ với tải nhẹ">

**Bảy luật cảnh báo đã nạp trong Prometheus**

<img src="../../docs/presentation/images/shot-alerts.png" alt="Bảy luật cảnh báo đã nạp trong Prometheus">

## Từ số đo đến cảnh báo

<img src="images/flow-vi.png" alt="MariaDB → Exporter → Prometheus → Grafana">

## Các tệp bạn sẽ dùng

| Thành phần | Nhiệm vụ |
| --- | --- |
| sql/exporter-user.sql | Tạo tài khoản exporter |
| exporter/ | Tệp my.cnf có cấu hình TLS và các tham số gợi ý |
| prometheus/ | Luật cảnh báo và unit test của chúng |
| grafana/ | Tệp JSON dashboard và provisioning |
| demo/ | Demo Docker Compose và smoke test |
| scripts/check_dashboards.py | Kiểm cấu trúc dashboard và các số đo được dùng |

## Nối với dịch vụ của bạn

1. Chạy sql/exporter-user.sql bằng tài khoản admin
2. Cài mysqld_exporter 0.21 trở lên trên máy truy cập được database
3. Thêm target và luật vào Prometheus rồi nhập dashboard

```bash
# local demo: MariaDB, exporter, Prometheus, Grafana
demo/gen-certs.sh
cp demo/.env.example demo/.env     # set passwords
docker compose -f demo/compose.yaml up -d --wait
demo/smoke.sh

# Grafana     http://127.0.0.1:3000
# Prometheus  http://127.0.0.1:9090
```

## Trước khi dùng thật

- **Ngưỡng chỉ là điểm khởi đầu.** 80 % kết nối, trễ 30 giây, 1 truy vấn chậm mỗi giây. Hãy chỉnh theo từng dịch vụ
- **Chỉ có phía database.** Không thu thập CPU, RAM, đĩa của máy, chỉ có số liệu MariaDB báo ra
- **Không mở exporter ra ngoài.** Mặc định chỉ nghe ở 127.0.0.1. Đừng đặt trên địa chỉ công khai

## Xem trước bài giới thiệu

[<img src="images/deck-vi.png" alt="Xem trước bài giới thiệu">](vdb-mariadb-observability-vi.pdf)
