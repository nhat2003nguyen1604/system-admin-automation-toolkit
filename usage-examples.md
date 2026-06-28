# Usage Examples & Sample Output

## backup.sh

```
$ ./backup.sh
2026-06-27 02:00:01 | Starting backup of /home/user/documents
2026-06-27 02:00:03 | SUCCESS: Created backup_2026-06-27_02-00-01.tar.gz (45M)
2026-06-27 02:00:03 | Cleaning up backups older than 7 days...
2026-06-27 02:00:03 | Deleted old backup: /home/user/backups/backup_2026-06-18_02-00-01.tar.gz
2026-06-27 02:00:03 | Backup job finished.
```

## monitor.py

```
$ python3 monitor.py --config monitor_config.json
2026-06-27 14:32:10 | INFO | === Monitor run started ===
2026-06-27 14:32:11 | INFO | CPU usage: 34.2%
2026-06-27 14:32:11 | INFO | RAM usage: 61.5%
2026-06-27 14:32:11 | INFO | Disk usage (/): 92.3%
2026-06-27 14:32:11 | WARNING | ALERT: ⚠️ High disk usage on /: 92.3% (threshold: 85%)
2026-06-27 14:32:11 | INFO | === Monitor run finished ===
```

If a `webhook_url` is set in the config, the alert above is also posted to a
Discord/Slack channel automatically.

## bulk_create_users.sh

```
$ sudo ./bulk_create_users.sh users_example.csv
2026-06-27 15:01:00 | === Starting bulk user creation from users_example.csv ===
2026-06-27 15:01:00 | Created group: developers
2026-06-27 15:01:00 | CREATED: jdoe (John Doe) | group=developers | temp_password=Xk9!mQ2vLp4Z
2026-06-27 15:01:00 | Created group: marketing
2026-06-27 15:01:00 | CREATED: asmith (Anna Smith) | group=marketing | temp_password=Tr8&nW1jYq6F
2026-06-27 15:01:00 | === Bulk user creation finished. See user_creation.log for temporary passwords. ===
```

## Bulk-CreateADUsers.ps1

```
PS> .\Bulk-CreateADUsers.ps1 -CsvPath ".\ad_users_example.csv"
CREATED: jdoe (John Doe)
CREATED: asmith (Anna Smith)
CREATED: bwayne (Bruce Wayne)

Done. Results saved to user_creation_log_2026-06-27_150300.csv
IMPORTANT: This file contains plaintext temporary passwords. Secure or delete it after distributing credentials.
```
