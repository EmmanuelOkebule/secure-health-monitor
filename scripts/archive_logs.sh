#!/usr/bin/env bash
# archive_logs.sh - compress the health log and upload it to S3
set -uo pipefail
umask 027
export PATH=/usr/local/bin:/usr/bin:/bin:/snap/bin
export AWS_DEFAULT_REGION=eu-north-1

BUCKET="BUCKET"
LOG=/var/log/monitor/archive.log
SRC=/var/log/monitor/health_check.log
ARCHIVE="/tmp/logs-$(hostname)-$(date +%F-%H%M).tar.gz"

log() { echo "$(date '+%F %T') [$1] $2" >> "$LOG"; }

if [ ! -f "$SRC" ]; then
  log ERROR "Source log $SRC not found"
  exit 1
fi

if tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")" 2>>"$LOG"; then
  if aws s3 cp "$ARCHIVE" "s3://${BUCKET}/logs/$(basename "$ARCHIVE")" >>"$LOG" 2>&1; then
    log INFO "Uploaded $(basename "$ARCHIVE")"
  else
    log ERROR "S3 upload failed"
  fi
  rm -f "$ARCHIVE"
else
  log ERROR "Compression failed"
fi
