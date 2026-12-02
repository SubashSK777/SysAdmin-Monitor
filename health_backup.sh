#!/bin/bash
set -u

# --- 1. CONFIGURATION VARIABLES ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_DIR="${BASE_DIR:-$SCRIPT_DIR}"
SOURCE_DIR="$BASE_DIR/target_data"
BACKUP_DIR="$BASE_DIR/backups"
LOG_FILE="$BASE_DIR/logs/system.log"
THRESHOLD="${THRESHOLD:-80}"
TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

mkdir -p "$BACKUP_DIR" "$BASE_DIR/logs"

{
    echo "=========================================="
    echo "[$TIMESTAMP] Starting System Health & Backup"
} >> "$LOG_FILE"

# --- 2. SYSTEM HEALTH TELEMETRY ---
CPU_LOAD=$(uptime | awk -F'load average:' '{print $2}' | xargs)
RAM_USED=$(free -m | awk '/Mem:/ {printf "%.1f%% (%dMB/%dMB)", $3/$2*100, $3, $2}')
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | tr -d '%')

{
    echo "CPU Load Average : $CPU_LOAD"
    echo "RAM Utilization  : $RAM_USED"
    echo "Root Disk Usage  : ${DISK_USAGE}%"
} >> "$LOG_FILE"

# --- 3. THRESHOLD ALERTING ---
if [ "$DISK_USAGE" -ge "$THRESHOLD" ]; then
    echo "[WARNING] Disk usage (${DISK_USAGE}%) reached or exceeded ${THRESHOLD}%!" >> "$LOG_FILE"
else
    echo "[OK] Disk usage is within safe limits (less than ${THRESHOLD}%)." >> "$LOG_FILE"
fi

# --- 4. COMPRESSED ARCHIVE BACKUP ---
if [ ! -d "$SOURCE_DIR" ]; then
    echo "[ERROR] Source directory does not exist: $SOURCE_DIR" >> "$LOG_FILE"
    exit 1
fi

BACKUP_FILE="$BACKUP_DIR/backup_${TIMESTAMP}.tar.gz"
if tar -czf "$BACKUP_FILE" -C "$SOURCE_DIR" .; then
    echo "[SUCCESS] Backup created at: $BACKUP_FILE" >> "$LOG_FILE"
else
    echo "[ERROR] Backup creation failed!" >> "$LOG_FILE"
    exit 1
fi

# --- 5. 7-DAY RETENTION CLEANUP ---
DELETED_COUNT=$(find "$BACKUP_DIR" -type f -name "*.tar.gz" -mtime +7 -print -delete | wc -l)
echo "[CLEANUP] Removed $DELETED_COUNT archive(s) older than 7 days." >> "$LOG_FILE"
