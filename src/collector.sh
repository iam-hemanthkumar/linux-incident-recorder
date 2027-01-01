#!/bin/bash
# collector.sh - saves the status and recent logs of a service
# Usage: collector.sh <service-name>

# stop on errors, unset variables and failed pipes
set -euo pipefail

# A service name is required
if [[ -z "${1:-}" ]]; then
	echo "Usage: "$0" <service name>"
	exit 2
fi

service_name="$1"

# Keep reports in the project folder, whenever the script is run from
script_dir="$(dirname "$(readlink -f "$0")")"
report_dir="$script_dir/../reports"

# New folders and files are readable only by their owner
umask 077
mkdir -p "$report_dir"

# Date and time make each report name unique 
timestamp="$(date +'%F_%H-%M-%S')"
report_file="$report_dir/${service_name}_${timestamp}.txt"

# Service status
echo "==== SERVICE STATUS ====" > "$report_file"
# A failed service returns non-zero, so "|| true" keeps the script going
systemctl status "$service_name" --no-pager >> "$report_file" 2>&1 || true

# Last 20 log lines
printf '\n==== RECENT LOGS ====\n' >> "$report_file"
journalctl -u "$service_name" -n 20 >> "$report_file" 2>&1 || true

# MEMORY SECTION
printf '\n==== MEMORY ====\n' >> "$report_file"
free -h >> "$report_file" 2>&1 || true

# DISK SECTION
printf '\n==== DISK ====\n' >> "$report_file"
df -h >> "$report_file" 2>&1 || true

# INODE SECTION
printf '\n==== INODE ====\n' >> "$report_file"
df -i >> "$report_file" 2>&1 || true

# PORTS SECTION
printf '\n==== PORTS ====\n' >> "$report_file"
ss -tulpn >> "$report_file" 2>&1 || true

# TOP PROCESSES SECTION
printf '\n==== TOP 10 PROCESSES ====\n' >> "$report_file"
ps aux --sort=-%mem | head -n 10 >> "$report_file" 2>&1 || true

printf '\n==== COLLECTION COMPLETE ====\n' >> "$report_file"

# Replace values after password=, token= or secret= (any letter case)
sed -i -E 's/(password|token|secret)=[^[:space:]]+/\1=REDACTED/gI' "$report_file"

echo "Report saved: $report_file"
