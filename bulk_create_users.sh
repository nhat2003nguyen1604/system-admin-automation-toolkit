#!/bin/bash
#
# bulk_create_users.sh - Create multiple Linux users from a CSV file
#
# CSV format (no header row needed), one user per line:
#   username,full_name,group
#
# Example:
#   jdoe,John Doe,developers
#   asmith,Anna Smith,marketing
#
# Usage: sudo ./bulk_create_users.sh users.csv

set -euo pipefail

if [ "${EUID}" -ne 0 ]; then
    echo "ERROR: This script must be run as root. Use sudo."
    exit 1
fi

CSV_FILE="${1:-}"
LOG_FILE="user_creation.log"

if [ -z "$CSV_FILE" ] || [ ! -f "$CSV_FILE" ]; then
    echo "Usage: sudo ./bulk_create_users.sh <users.csv>"
    exit 1
fi

if ! command -v openssl &> /dev/null; then
    echo "ERROR: openssl is required to generate temporary passwords."
    exit 1
fi

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') | $1" | tee -a "$LOG_FILE"
}

log "=== Starting bulk user creation from $CSV_FILE ==="

while IFS=',' read -r username full_name group || [ -n "${username:-}" ]; do
    # Skip empty lines.
    [ -z "${username// }" ] && continue

    # Trim whitespace.
    username="$(echo "$username" | xargs)"
    full_name="$(echo "${full_name:-}" | xargs)"
    group="$(echo "${group:-}" | xargs)"

    if ! [[ "$username" =~ ^[a-z_][a-z0-9_-]*[$]?$ ]]; then
        log "SKIPPED: Invalid Linux username '$username'."
        continue
    fi

    if id "$username" &> /dev/null; then
        log "SKIPPED: User '$username' already exists."
        continue
    fi

    # Ensure group exists, create it if needed.
    if [ -n "$group" ] && ! getent group "$group" &> /dev/null; then
        groupadd "$group"
        log "Created group: $group"
    fi

    # Create the user with a home directory and Bash shell.
    if [ -n "$group" ]; then
        useradd -m -c "$full_name" -g "$group" -s /bin/bash "$username"
    else
        useradd -m -c "$full_name" -s /bin/bash "$username"
    fi

    # Generate a random temporary password.
    TEMP_PASS="$(openssl rand -base64 18)"
    echo "$username:$TEMP_PASS" | chpasswd

    # Force password change on first login.
    chage -d 0 "$username"

    log "CREATED: $username ($full_name) | group=$group | temp_password=$TEMP_PASS"

done < "$CSV_FILE"

log "=== Bulk user creation finished. See $LOG_FILE for temporary passwords. ==="
echo ""
echo "IMPORTANT: Temporary passwords were saved in $LOG_FILE in plain text."
echo "For real environments, distribute credentials securely and delete or protect this log file."
