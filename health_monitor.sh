#!/usr/bin/env bash
# Linux Server Health Monitor: checks CPU, memory, disk and one process.
# Exit code: 0 = healthy, 1 = at least one alert.
set -u

CPU_LIMIT=${CPU_LIMIT:-80}
MEM_LIMIT=${MEM_LIMIT:-80}
DISK_LIMIT=${DISK_LIMIT:-80}
PROCESS=${PROCESS:-cron}
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_FILE=${LOG_FILE:-"$SCRIPT_DIR/health.log"}
status=0

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1 $2" | tee -a "$LOG_FILE"
}

check() {   # name, value, limit
    if [ "$2" -ge "$3" ]; then
        log "ALERT" "$1 usage ${2}% (limit ${3}%)"
        status=1
    else
        log "OK" "$1 usage ${2}%"
    fi
}

cpu_usage() {
    # /proc/stat holds running totals, so compare two readings 1 second apart
    local u n s i w q sq st rest total1 idle1 total2 idle2
    read -r _ u n s i w q sq st rest < /proc/stat
    total1=$((u+n+s+i+w+q+sq+st)); idle1=$((i+w))
    sleep 1
    read -r _ u n s i w q sq st rest < /proc/stat
    total2=$((u+n+s+i+w+q+sq+st)); idle2=$((i+w))
    local diff=$((total2-total1))
    [ "$diff" -eq 0 ] && { echo 0; return; }
    echo $(( 100 * (diff - (idle2-idle1)) / diff ))
}

mem_usage() {
    awk '/^MemTotal/ {t=$2} /^MemAvailable/ {a=$2} END {printf "%d", (t-a)*100/t}' /proc/meminfo
}

disk_usage() {
    df -P / | awk 'NR==2 {gsub("%",""); print $5}'
}

check "CPU" "$(cpu_usage)" "$CPU_LIMIT"
check "Memory" "$(mem_usage)" "$MEM_LIMIT"
check "Disk" "$(disk_usage)" "$DISK_LIMIT"

if pgrep -x "$PROCESS" > /dev/null; then
    log "OK" "process '$PROCESS' is running"
else
    log "ALERT" "process '$PROCESS' is not running"
    status=1
fi

exit $status
