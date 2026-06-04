# SRE Real-Time Monitoring System — Architecture

## System Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          SRE MONITORING SYSTEM                              │
│                              (Bash-Based)                                   │
└─────────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────────┐
                              │   Cron Daemon   │  ← Scheduler (runs every X min)
                              │   (systemd)     │
                              └────────┬────────┘
                                       │
                                       ▼ triggers
┌─────────────────────────────────────────────────────────────────────────────┐
│                           main-monitor.sh                                   │
│                    (Orchestrator / Entry Point)                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌───────────────────┐   │
│  │ CPU Monitor │  │ Disk Monitor│  │Svc Monitor  │  │ Website Checker   │   │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └─────────┬─────────┘   │
│         │                │                │                   │             │
└─────────┼────────────────┼────────────────┼───────────────────┼─────────────┘
          │                │                │                   │
          ▼                ▼                ▼                   ▼
   ┌────────────┐   ┌────────────┐   ┌────────────┐   ┌────────────┐
   │  cpu.log   │   │ disk.log   │   │service.log │   │ uptime.log │
   └────────────┘   └────────────┘   └────────────┘   └────────────┘
          │                │                │                   │
          └────────────────┴────────────────┴───────────────────┘
                                   │
                                   ▼
                    ┌──────────────────────────┐
                    │     alert-detector.sh    │
                    │   (Scans logs for issues) │
                    └────────────┬─────────────┘
                                 │
            ┌────────────────────┼────────────────────┐
            │                    │                    │
            ▼                    ▼                    ▼
     ┌────────────┐      ┌────────────┐      ┌────────────┐
     │  ALERT     │      │AUTO-HEALER │      │   EMAIL    │
     │  (stdout)  │      │ (restart   │      │  (future)  │
     │            │      │  service)  │      │            │
     └────────────┘      └────────────┘      └────────────┘
```

---

## Component Breakdown

### 1. Cron Scheduler (Trigger Layer)
- **File:** System-level (crontab)
- **Purpose:** Initiates monitoring at regular intervals
- **Frequency:** Configurable (e.g., every 1-5 minutes)
- **Calls:** `main-monitor.sh`

### 2. main-monitor.sh (Orchestrator)
- **File:** `/mnt/d/sre-monitoring-system/scripts/main-monitor.sh`
- **Purpose:** Entry point that runs all monitoring modules
- **Actions:**
  - Calls individual monitoring scripts
  - Centralizes execution flow
  - Manages log rotation/cleanup

### 3. Monitoring Modules (Workers)

#### 3.1 CPU Monitor
- **File:** `monitor-cpu.sh`
- **Checks:** CPU usage percentage
- **Threshold:** Configurable (default: 80%)
- **Output:** `logs/cpu.log`

#### 3.2 Disk Monitor
- **File:** `monitor-disk.sh`
- **Checks:** Disk usage percentage
- **Threshold:** Configurable (default: 85%)
- **Output:** `logs/disk.log`

#### 3.3 Service Monitor
- **File:** `monitor-services.sh`
- **Checks:** Critical service status (running/stopped)
- **Services:** Configurable list (nginx, ssh, docker, etc.)
- **Output:** `logs/service.log`

#### 3.4 Website Checker
- **File:** `check-website.sh`
- **Checks:** HTTP status codes, response time
- **URLs:** Configurable list
- **Output:** `logs/uptime.log`

### 4. Log Files (Data Layer)
- **Location:** `/mnt/d/sre-monitoring-system/logs/`
- **Format:** Timestamped entries
- **Rotation:** Automatic (keep last N days)

### 5. Alert Detector
- **File:** `alert-detector.sh`
- **Purpose:** Scans logs for threshold breaches
- **Actions:**
  - Detects WARNING/CRITICAL patterns
  - Triggers auto-healer for recoverable issues
  - Outputs alerts to console/file

### 6. Auto-Healer
- **File:** `auto-heal.sh`
- **Purpose:** Attempts automatic recovery
- **Capabilities:**
  - Restart failed services
  - Clear temp files if disk full
  - Kill runaway processes (CPU)

---

## Workflow (Step-by-Step)

```
┌────────────────────────────────────────────────────────────────────┐
│ STEP 1: SCHEDULE                                                   │
│ Cron wakes up every X minutes                                      │
└─────────────────────┬──────────────────────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────────────────────┐
│ STEP 2: ORCHESTRATE                                                │
│ main-monitor.sh starts execution                                   │
└─────────────────────┬──────────────────────────────────────────────┘
                      │
          ┌───────────┼───────────┬───────────┐
          ▼           ▼           ▼           ▼
┌────────────────────────────────────────────────────────────────────┐
│ STEP 3: COLLECT METRICS                                            │
│ Each monitor script runs in parallel/sequence:                     │
│   • Check CPU usage → write to cpu.log                             │
│   • Check disk usage → write to disk.log                           │
│   • Check services → write to service.log                          │
│   • Check websites → write to uptime.log                           │
└─────────────────────┬──────────────────────────────────────────────┘
                      │
                      ▼
┌────────────────────────────────────────────────────────────────────┐
│ STEP 4: ANALYZE                                                    │
│ alert-detector.sh reads all log files                              │
│   • Compares values against thresholds                             │
│   • Identifies anomalies                                           │
└─────────────────────┬──────────────────────────────────────────────┘
                      │
          ┌───────────┴───────────┐
          │                       │
          ▼                       ▼
┌──────────────────┐     ┌──────────────────┐
│  All OK?         │     │ Issues Found?    │
│  → Log status    │     │ → Trigger alerts │
│  → Exit cleanly    │     │ → Call auto-heal │
└──────────────────┘     └────────┬─────────┘
                                  │
                                  ▼
┌────────────────────────────────────────────────────────────────────┐
│ STEP 5: AUTO-HEAL (if enabled)                                     │
│ auto-heal.sh attempts recovery:                                    │
│   • Service down? → restart it                                       │
│   • Disk full? → clear temp                                        │
│   • High CPU? → alert only (manual)                                  │
└────────────────────────────────────────────────────────────────────┘
```

---

## File Structure

```
/mnt/d/sre-monitoring-system/
├── scripts/
│   ├── main-monitor.sh       # Orchestrator
│   ├── monitor-cpu.sh        # CPU checker
│   ├── monitor-disk.sh       # Disk checker
│   ├── monitor-services.sh   # Service checker
│   ├── check-website.sh      # Website uptime checker
│   ├── alert-detector.sh     # Log analyzer
│   └── auto-heal.sh          # Auto-recovery
├── logs/
│   ├── cpu.log               # CPU metrics history
│   ├── disk.log              # Disk usage history
│   ├── service.log           # Service status history
│   ├── uptime.log            # Website check history
│   └── alerts.log            # Alert history
├── config/
│   ├── thresholds.conf       # Alert thresholds
│   └── services.conf         # Services to monitor
└── docs/
    └── ARCHITECTURE.md       # This document
```

---

## Data Flow Diagram

```
                    ┌─────────────────┐
                    │   System Under  │
                    │    Monitoring   │
                    └────────┬────────┘
                             │
              ┌──────────────┼──────────────┐
              │              │              │
              ▼              ▼              ▼
        ┌────────┐     ┌────────┐     ┌────────┐
        │  CPU   │     │  Disk  │     │Network │
        └───┬────┘     └───┬────┘     └────────┘
            │              │
            ▼              ▼
    ┌──────────────────────────────────┐
    │      Monitoring Scripts          │
    │  (Extract & Transform metrics)   │
    └──────────────┬───────────────────┘
                   │
                   ▼
    ┌──────────────────────────────────┐
    │         Log Files                │
    │   (Structured time-series data)  │
    └──────────────┬───────────────────┘
                   │
                   ▼
    ┌──────────────────────────────────┐
    │      Alert Detector              │
    │   (Pattern matching on logs)     │
    └──────────────┬───────────────────┘
                   │
       ┌───────────┴───────────┐
       │                       │
       ▼                       ▼
┌────────────┐         ┌────────────────┐
│  Alerts    │         │  Auto-Healer   │
│ (notify)   │         │ (take action)  │
└────────────┘         └────────────────┘
```

---

## Configuration Points

| Config File | Purpose | Example Settings |
|-------------|---------|------------------|
| `thresholds.conf` | Alert thresholds | CPU_WARN=80, DISK_WARN=85 |
| `services.conf` | Services to watch | nginx, ssh, mysql |
| `websites.conf` | URLs to check | https://example.com |
| `cron.schedule` | How often to run | */5 * * * * |

---

## Future Enhancements

1. **Email Alerts** → SMTP integration
2. **Grafana Dashboards** → Metrics export to Prometheus/Grafana
3. **Kubernetes** → Container/pod health checks
4. **Slack Integration** → Real-time notifications
5. **Historical Analysis** → Trend detection

---

## Why Bash?

- **Zero dependencies** — works on any Linux system
- **Fast startup** — no runtime overhead
- **Easy to understand** — transparent logic
- **Portable** — runs on servers, containers, VMs
- **Integrates** natively with cron, systemd, syslog
