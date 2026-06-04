#!/bin/bash
###############################################################################
# SRE Real-Time Monitoring System - CPU Monitor
# File: monitor-cpu.sh
# Purpose: Checks current CPU usage and logs it
###############################################################################

# Get the script's directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
CONFIG_DIR="$PROJECT_ROOT/config"
LOG_DIR="$PROJECT_ROOT/logs"

# Source configuration
source "$CONFIG_DIR/thresholds.conf"

# Ensure log directory exists
mkdir -p "$LOG_DIR"

# Log file
CPU_LOG="$LOG_DIR/cpu.log"

# Get CPU usage using top (100% - idle%)
# This reads CPU statistics and calculates usage
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)

# If top didn't work, try alternative method
if [ -z "$CPU_USAGE" ] || [ "$CPU_USAGE" = "0.0" ]; then
    # Alternative: read from /proc/stat
    CPU_USAGE=$(grep 'cpu ' /proc/stat | awk '{usage=($2+$4)*100/($2+$4+$5)} END {printf "%.1f", usage}')
fi

# Determine status based on thresholds
if (( $(echo "$CPU_USAGE >= $CPU_CRITICAL" | bc -l) )); then
    STATUS="CRITICAL"
elif (( $(echo "$CPU_USAGE >= $CPU_WARNING" | bc -l) )); then
    STATUS="WARNING"
else
    STATUS="OK"
fi

# Log the result with timestamp
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$TIMESTAMP] CPU_USAGE=$CPU_USAGE% STATUS=$STATUS THRESHOLD_WARNING=$CPU_WARNING THRESHOLD_CRITICAL=$CPU_CRITICAL" >> "$CPU_LOG"

# Output to console for visibility
echo "  CPU: $CPU_USAGE% ($STATUS)"
