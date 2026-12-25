# Linux Server Health Monitor

A Bash script that checks CPU, memory, disk usage and one running process, writes the results to a log and flags problems.

## Features
- Configurable limits (default 80%) and process name (default `cron`)
- Timestamped `OK` / `ALERT` entries in `health.log`
- Exit code `1` on any alert, so other tools can react
- Can be scheduled with cron

## Run
```bash
chmod +x health_monitor.sh
./health_monitor.sh
```
Test an alert:
```bash
DISK_LIMIT=1 PROCESS=nothing ./health_monitor.sh
```

## Schedule every 5 minutes
Run `crontab -e` and add (use your own path):
```
*/5 * * * * /home/YOUR_USER/linux-server-health-monitor/health_monitor.sh >/dev/null 2>&1
```

## View alerts
```bash
grep ALERT health.log
```

## Limitations
Alerts are only logged (no email or message), only the root disk is checked, and the log is not rotated.
