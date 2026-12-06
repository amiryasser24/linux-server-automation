#!/bin/bash

LOG_FILE="/var/log/system_monitor.log"

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

CPU_USAGE=$(top -bn2 -d1 | grep "Cpu(s)" | tail -1 | awk '{print $2 + $4}')

MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f%%", $3/$2 * 100}')

DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')

UPTIME=$(uptime -p)

LOAD_AVERAGE=$(uptime | awk -F'load average:' '{print $2}' | xargs)

echo "===== System Monitor Report =====" >> "$LOG_FILE"
echo "Timestamp: $TIMESTAMP" >> "$LOG_FILE"
echo "CPU Usage: $CPU_USAGE%" >> "$LOG_FILE"
echo "Memory Usage: $MEMORY_USAGE" >> "$LOG_FILE"
echo "Disk Usage: $DISK_USAGE" >> "$LOG_FILE"
echo "Uptime: $UPTIME" >> "$LOG_FILE"
echo "Load Average: $LOAD_AVERAGE" >> "$LOG_FILE"
echo "=================================" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"



