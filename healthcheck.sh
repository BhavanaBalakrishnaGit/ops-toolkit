#!/usr/bin/env bash
set -euo pipefail

echo "========================================"
echo "       SYSTEM HEALTH CHECK REPORT       "
echo "========================================"

echo -e "\n--- DISK USAGE ---"
df -h

echo -e "\n--- MEMORY USAGE ---"
free -h

echo -e "\n--- SYSTEM LOAD ---"
uptime

echo -e "\n--- TOP 5 CPU PROCESSES ---"
ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu | head -n 6

echo -e "\n--- LAST 20 JOURNAL LOGS ---"
journalctl -n 20 --no-pager || echo "journalctl not available in this WSL environment"

DISK_USAGE=$(df -P / | awk 'NR==2 {print $5}' | tr -d '%')

echo -e "\n========================================"
if [ "$DISK_USAGE" -gt 80 ]; then
    echo "CRITICAL: Root disk usage is at ${DISK_USAGE}% (Threshold: 80%)"
    exit 1
else
    echo "OK: Root disk usage is at ${DISK_USAGE}%"
    exit 0
fi
