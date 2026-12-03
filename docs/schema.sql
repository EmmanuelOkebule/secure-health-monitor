-- Schema for the health monitor database (RDS MySQL)
-- Run as the admin user. Replace the password placeholder before running.

CREATE DATABASE IF NOT EXISTS monitor;
USE monitor;

CREATE TABLE IF NOT EXISTS health_metrics (
  id INT AUTO_INCREMENT PRIMARY KEY,
  recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  hostname VARCHAR(64),
  cpu_pct DECIMAL(5,2),
  mem_pct DECIMAL(5,2),
  disk_pct INT,
  failed_ssh INT,
  status VARCHAR(10)
);

-- Least-privilege user for the cron scripts: insert and read only.
CREATE USER IF NOT EXISTS 'monitor_app'@'%' IDENTIFIED BY 'CHOOSE_A_STRONG_PASSWORD';
GRANT INSERT, SELECT ON monitor.health_metrics TO 'monitor_app'@'%';
FLUSH PRIVILEGES;
