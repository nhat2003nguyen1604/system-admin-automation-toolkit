#!/bin/bash
#
# backup.sh - Automated backup script with rotation and logging
# Author: Trong Nguyen
# License: MIT
#
# Usage: ./backup.sh [config_file]
# If no config file is provided, defaults to ./backup.conf

set -euo pipefail

# ============================================
# Load configuration
# ============================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="${1:-$SCRIPT_DIR/backup.conf}"

if [ -f "$CONFIG_FILE" ]; then
    # shellcheck source=/dev/null
    source "$CONFIG_FILE"
else
    echo "ERROR: Config file not found at $CONFIG_FILE"
    echo "Copy backup.conf.example to backup.conf and edit it first."
    exit 1
fi

# ============================================
# Defaults (overridable in backup.conf)
# ============================================
SOURCE_DIR="${SOURCE_DIR:-/home/$USER/documents}"
BACKUP_DIR="${BACKUP_DIR:-/home/$USER/backups}"
DAYS_TO_KEEP="${DAYS_TO_KEEP:-7}"
LOG_FILE="${LOG_FILE:-$BACKUP_DIR/backup.log}"
NOTIFY_EMAIL="${NOTIFY_EMAIL:-}"
DATE="$(date +%Y-%m-%d_%H-%M-%S)"
BACKUP_NAME="backup_${DATE}.tar.gz"

# ============================================
# Validation
# ============================================
if ! [[ "$DAYS_TO_KEEP" =~ ^[0-9]+$ ]]; then
    echo "ERROR: DAYS_TO_KEEP must be a non-negative integer."
    exit 1
fi

mkdir -p "$BACKUP_DIR"

# ============================================
# Functions
# ============================================
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

notify() {
    local subject="$1"
    local body="$2"

    if [ -n "$NOTIFY_EMAIL" ] && command -v mail &> /dev/null; then
        echo "$body" | mail -s "$subject" "$NOTIFY_EMAIL"
    fi
}

cleanup_old_backups() {
    log "Cleaning up backups older than ${DAYS_TO_KEEP} days..."
    find "$BACKUP_DIR" -type f -name "backup_*.tar.gz" -mtime +"$DAYS_TO_KEEP" -print -delete | while read -r file; do
        log "Deleted old backup: $file"
    done
}

# ============================================
# Main
# ============================================
if [ ! -d "$SOURCE_DIR" ]; then
    log "ERROR: Source directory '$SOURCE_DIR' does not exist."
    notify "Backup FAILED" "Source directory $SOURCE_DIR not found."
    exit 1
fi

log "Starting backup of $SOURCE_DIR"

if tar -czf "$BACKUP_DIR/$BACKUP_NAME" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")" 2>>"$LOG_FILE"; then
    SIZE="$(du -h "$BACKUP_DIR/$BACKUP_NAME" | cut -f1)"
    log "SUCCESS: Created $BACKUP_NAME ($SIZE)"
    notify "Backup SUCCESS" "Backup $BACKUP_NAME created successfully ($SIZE)."
else
    log "ERROR: Backup failed for $SOURCE_DIR"
    notify "Backup FAILED" "Backup of $SOURCE_DIR failed. Check $LOG_FILE for details."
    exit 1
fi

cleanup_old_backups

log "Backup job finished."
