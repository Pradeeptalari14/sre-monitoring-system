#!/bin/bash
###############################################################################
# SRE Real-Time Monitoring System - Disk Monitor
# File: monitor-disk.sh
# Purpose: Checks disk usage and logs it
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
DISK_LOG="$LOG_DIR/disk.log"

# Get disk usage for root partition (/) using df command
# awk extracts: filesystem, size, used, available, usage%, mount point
DISK_INFO=$(df -h / | awk 'NR==2 {print $1,$2,$3,$4,$5,$6}')
FILESYSTEM=$(echo $DISK_INFO | awk '{print $1}')
TOTAL=$(echo $DISK_INFO | awk '{print $2}')
USED=$(echo $DISK_INFO | awk '{print $3}')
AVAILABLE=$(echo $DISK_INFO | awk '{print $4}')
USAGE_PERCENT=$(echo $DISK_INFO | awk '{print $5}' | tr -d '%')
MOUNT_POINT=$(echo $DISK_INFO | awk '{print $6}')

# Determine status based on thresholds
if [ "$USAGE_PERCENT" -ge "$DISK_CRITICAL" ]; then
    STATUS="CRITICAL"
elif [ "$USAGE_PERCENT" -ge "$DISK_WARNING" ]; then
    STATUS="WARNING"
else
    STATUS="OK"
fi

# Log the result with timestamp
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "[$TIMESTAMP] FILESYSTEM=$FILESYSTEM MOUNT=$MOUNT_POINT TOTAL=$TOTAL USED=$USED AVAILABLE=$AVAILABLE USAGE=${USAGE_PERCENT}% STATUS=$STATUS THRESHOLD_WARNING=$DISK_WARNING THRESHOLD_CRITICAL=$DISK_CRITICAL" >> "$DISK_LOG"

# Output to console for visibility
echo "  Disk ($MOUNT_POINT): ${USAGE_PERCENT}% used ($STATUS)"
