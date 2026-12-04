#!/usr/bin/env bash
# health_check.sh - collect health metrics, log warnings, insert a row into RDS
set -uo pipefail
umask 027                                   # new log files become 640
export PATH=/usr/local/bin:/usr/bin:/bin:/snap/bin   # cron's PATH is minimal

LOG=/var/log/monitor/health_check.log
CPU_MAX=85
MEM_MAX=85
DISK_MAX=80
SSH_FAIL_MAX=10
STATUS="OK"

log()  { echo "$(date '+%F %T') [$1] $2" >> "$LOG"; }
warn() { STATUS="WARN"; log WARN "$1"; }
gt()   { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a > b) }'; }   # decimal a > b

# --- Collect metrics ---
CPU=$(vmstat 1 2 | tail -1 | awk '{printf "%.2f", 100 - $15}')
MEM=$(free | awk '/^Mem:/ {printf "%.2f", $3 / $2 * 100}')
DISK=$(df / | awk 'NR==2 {gsub("%", ""); print $5}')
FAILED=$(journalctl -u ssh --since "5 minutes ago" --no-pager 2>/dev/null | grep -c "Invalid user")
FAILED=${FAILED:-0}

# --- Threshold checks ---
if gt "$CPU" "$CPU_MAX"; then warn "CPU at ${CPU}%"; fi
if gt "$MEM" "$MEM_MAX"; then warn "Memory at ${MEM}%"; fi
if [ "$DISK" -gt "$DISK_MAX" ]; then warn "Disk at ${DISK}%"; fi
if [ "$FAILED" -gt "$SSH_FAIL_MAX" ]; then warn "Failed SSH attempts: ${FAILED}"; fi

# --- Service checks ---
for svc in nginx ssh cron; do
  if ! systemctl is-active --quiet "$svc"; then
    warn "Service ${svc} is not running"
  fi
done

# --- Save to RDS ---
if mysql --connect-timeout=10 -e "INSERT INTO health_metrics
    (hostname, cpu_pct, mem_pct, disk_pct, failed_ssh, status)
    VALUES ('$(hostname)', $CPU, $MEM, $DISK, $FAILED, '$STATUS');" 2>>"$LOG"; then
  log INFO "Recorded cpu=${CPU} mem=${MEM} disk=${DISK} failed_ssh=${FAILED} status=${STATUS}"
else
  log ERROR "DB insert failed"
fi
