#!/bin/bash
###############################################################################
# SRE Real-Time Monitoring System - Main Orchestrator
# File: main-monitor.sh
# Purpose: Central entry point that coordinates all monitoring activities
###############################################################################

# Get the script's directory (handles being called from anywhere)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Configuration paths
CONFIG_DIR="$PROJECT_ROOT/config"
LOG_DIR="$PROJECT_ROOT/logs"

# Source configuration files
source "$CONFIG_DIR/thresholds.conf"

# Ensure log directory exists
mkdir -p "$LOG_DIR"

# Timestamp for this run
RUN_TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
echo "========================================="
echo "SRE Monitor Started: $RUN_TIMESTAMP"
echo "========================================="

# Function to log with timestamp
log_with_timestamp() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

# Step 1: Run CPU Monitor
log_with_timestamp "Running CPU check..."
bash "$SCRIPT_DIR/monitor-cpu.sh"

# Step 2: Run Disk Monitor
log_with_timestamp "Running Disk check..."
bash "$SCRIPT_DIR/monitor-disk.sh"

# Step 3: Run Service Monitor
log_with_timestamp "Running Service check..."
bash "$SCRIPT_DIR/monitor-services.sh"

# Step 4: Run Website Checker
log_with_timestamp "Running Website check..."
bash "$SCRIPT_DIR/check-website.sh"

# Step 5: Analyze logs for alerts
log_with_timestamp "Analyzing logs for issues..."
bash "$SCRIPT_DIR/alert-detector.sh"

echo "========================================="
log_with_timestamp "Monitoring cycle complete"
echo "========================================="
