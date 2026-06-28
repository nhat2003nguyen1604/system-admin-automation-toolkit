# System Administration Automation Toolkit

A small IT/System Administration toolkit that automates common support tasks for Linux and Windows/Active Directory environments.

This project includes scripts for:

- Creating Linux users in bulk from a CSV file
- Creating Active Directory users in bulk from a CSV file
- Running automated backups with log files and backup rotation
- Monitoring CPU, RAM, and disk usage with optional webhook alerts

## Technologies Used

- Bash
- Python
- PowerShell
- Linux user management
- Active Directory / RSAT
- Cron jobs
- Webhook notifications

## Project Structure

```text
.
├── backup.sh                    # Automated backup script with rotation
├── backup.conf.example           # Example backup configuration
├── bulk_create_users.sh          # Bulk Linux user creation script
├── users_example.csv             # Example Linux user CSV
├── Bulk-CreateADUsers.ps1        # Bulk Active Directory user creation script
├── ad_users_example.csv          # Example AD user CSV
├── monitor.py                    # Lightweight system health monitor
├── monitor_config.json.example   # Example monitor configuration
├── requirements.txt              # Python dependencies
├── usage-examples.md             # Sample commands and outputs
└── .gitignore                    # Files excluded from Git
```

## 1. Automated Backup Script

`backup.sh` creates a compressed `.tar.gz` backup of a target directory, logs the result, and deletes old backups after a configurable number of days.

### Setup

```bash
cp backup.conf.example backup.conf
nano backup.conf
chmod +x backup.sh
```

### Run

```bash
./backup.sh
```

### Example cron job

Run every day at 2:00 AM:

```bash
0 2 * * * /path/to/backup.sh /path/to/backup.conf
```

## 2. Linux Bulk User Creation

`bulk_create_users.sh` creates local Linux users from a CSV file, creates missing groups, generates temporary passwords, and forces users to change their password at first login.

### CSV format

```csv
username,full_name,group
```

Example:

```csv
jdoe,John Doe,developers
asmith,Anna Smith,marketing
```

### Run

```bash
chmod +x bulk_create_users.sh
sudo ./bulk_create_users.sh users_example.csv
```

> Security note: This demo script writes temporary passwords to a local log file. In a real production environment, temporary credentials should be distributed securely and the log file should be deleted or protected immediately.

## 3. Active Directory Bulk User Creation

`Bulk-CreateADUsers.ps1` creates Active Directory users from a CSV file using the ActiveDirectory PowerShell module.

### Requirements

- Windows machine with RSAT installed
- ActiveDirectory PowerShell module
- Permission to create users in the target OU

### CSV format

```csv
Username,FullName,Department,OU
jdoe,John Doe,IT,"OU=Employees,DC=yourdomain,DC=local"
```

### Run

```powershell
.\Bulk-CreateADUsers.ps1 -CsvPath ".\ad_users_example.csv" -Domain "yourdomain.local"
```

> Security note: This script exports temporary passwords to a CSV log for lab/demo purposes. In real environments, protect or delete the file after distributing credentials securely.

## 4. System Health Monitor

`monitor.py` checks CPU, RAM, and disk usage. If usage exceeds the configured threshold, it logs an alert and can send the alert to a webhook such as Discord or Slack.

### Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp monitor_config.json.example monitor_config.json
```

### Run

```bash
python3 monitor.py --config monitor_config.json
```

### Example cron job

Run every 15 minutes:

```bash
*/15 * * * * /path/to/.venv/bin/python /path/to/monitor.py --config /path/to/monitor_config.json
```

## Sample Output

See [`usage-examples.md`](usage-examples.md) for sample commands and output.

## What This Project Demonstrates

This project demonstrates practical IT and System Administration skills, including:

- Automating repetitive administrative tasks
- Managing local Linux users and groups
- Working with Active Directory user provisioning
- Creating scheduled backups and retention policies
- Monitoring system resources
- Writing readable scripts with logging, validation, and configuration files
- Following basic security practices for local configuration and generated credentials

## Disclaimer

These scripts are intended for learning, lab, and portfolio use. Review and test carefully before using them in a production environment.
