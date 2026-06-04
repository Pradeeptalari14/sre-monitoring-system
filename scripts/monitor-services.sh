#!/bin/bash
###############################################################################
# SRE Real-Time Monitoring System - Service Monitor
# File: monitor-services.sh
# Purpose: Checks if critical services are running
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
SERVICE_LOG="$LOG_DIR/service.log"

# Timestamp for this run
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

# Check if services.conf exists
if [ ! -f "$CONFIG_DIR/services.conf" ]; then
    echo "[$TIMESTAMP] ERROR=services.conf not found" >> "$SERVICE_LOG"
    echo "  Service config not found!"
    exit 1
fi

# Read services from config file and check each one
echo "  Checking configured services..."

while IFS='|' read -r SERVICE_NAME DISPLAY_NAME AUTO_RESTART || [[ -n "$SERVICE_NAME" ]]; do
    # Skip empty lines and comments
    [[ -z "$SERVICE_NAME" || "$SERVICE_NAME" =~ ^# ]] && continue
    
    # Check if service is running using systemctl or service command
    if command -v systemctl &> /dev/null; then
        # Modern systemd-based systems
        if systemctl is-active --quiet "$SERVICE_NAME" 2>/dev/null; then
            STATUS="RUNNING"
            PID=$(systemctl show "$SERVICE_NAME" --property=MainPID --value 2>/dev/null | tr -d '\n')
        else
            STATUS="STOPPED"
            PID="N/A"
        fi
    else
        # Legacy systems
        if service "$SERVICE_NAME" status &> /dev/null; then
            STATUS="RUNNING"
            PID=$(pgrep -x "$SERVICE_NAME" | head -1)
            PID=${PID:-"N/A"}
        else
            STATUS="STOPPED"
            PID="N/A"
        fi
    fi
    
    # Log the result
    echo "[$TIMESTAMP] SERVICE=$SERVICE_NAME DISPLAY_NAME=$DISPLAY_NAME STATUS=$STATUS PID=$PID AUTO_RESTART=$AUTO_RESTART" >> "$SERVICE_LOG"
    
    # Output to console
    echo "    $DISPLAY_NAME ($SERVICE_NAME): $STATUS [PID: $PID]"
    
done < "$CONFIG_DIR/services.conf"
