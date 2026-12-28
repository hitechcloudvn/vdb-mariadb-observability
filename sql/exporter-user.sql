-- Least-privilege account for prometheus/mysqld_exporter on MariaDB 10.11 / 11.4 / 11.8.
-- Replace <exporter-password> (and the host part if you can restrict it to your
-- exporter's address). Run as an account that may grant these privileges.
--
--   PROCESS         SHOW ENGINE INNODB STATUS, information_schema.PROCESSLIST / INNODB_*
--   BINLOG MONITOR  SHOW BINARY LOGS / SHOW MASTER STATUS  (MariaDB name of REPLICATION CLIENT)
--   SLAVE MONITOR   SHOW SLAVE STATUS                      (replica lag metrics)
-- No SELECT on application data is granted: the default collectors do not need it.

CREATE USER IF NOT EXISTS 'exporter'@'%' IDENTIFIED BY '<exporter-password>';
ALTER USER 'exporter'@'%' REQUIRE SSL WITH MAX_USER_CONNECTIONS 3;
GRANT PROCESS, BINLOG MONITOR, SLAVE MONITOR ON *.* TO 'exporter'@'%';

-- Optional, only if you enable perf_schema.* collectors:
-- GRANT SELECT ON performance_schema.* TO 'exporter'@'%';
