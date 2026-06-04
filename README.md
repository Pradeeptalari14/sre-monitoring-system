# SRE Telemetry & Monitoring Observability Stack

An operational SRE monitoring setup utilizing Prometheus scraper instances, Alertmanager routing targets, and customized metric collectors designed to guarantee cloud environment reliability, service level agreement (SLA) status, and incident transparency.

---

## 📊 Architecture & Workflows

Below is the telemetry data-flow diagram showing how metrics are gathered, evaluated against rules, and routed as alerts to operation teams:

```mermaid
graph TD
    subgraph Compute Resources
        Host[EKS Worker Nodes] -->|Exposes:9100| Exporter[Node Exporter]
        K8s[Kubernetes Pods] -->|Exposes:metrics| KubeState[Kube-State-Metrics]
    end
    
    subgraph Prometheus Observability
        Prom[Prometheus Server] -->|Scrapes Metrics| Exporter
        Prom -->|Scrapes Metrics| KubeState
        Prom -.->|Reads Rules| Rules[alerts.yml Thresholds]
    end
    
    Prom -->|Dispatches Alarms| AM[Alertmanager Routing Engine]
    
    subgraph Alert Receivers
        AM -->|Critical Alerts| SMTP[SMTP Gateway]
        AM -->|Warning Alerts| Slack[Slack Webhook]
    end
    
    SMTP -->|Paging Email| Ops[Operations On-Call Team]
    Slack -->|Streams Alert| Channel[#sre-alerts Channel]
```

---

## 💡 What We Will Learn in This Repo

By studying and configuring this codebase, you will learn how to:
- **Build Scraper Schemes**: Map Prometheus scrape jobs to monitor physical servers and EKS endpoints.
- **Formulate Alerting Thresholds**: Structure Prometheus Alerting Rules (`alerts.yml`) using Prometheus Query Language (PromQL) to flag resource exhaustion.
- **Route Alerts dynamically**: Set up Alertmanager routing tables (`alertmanager.yml`) with grouping, resolution timeouts, and multi-channel destinations.
- **Integrate Slack and SMTP receivers**: Connect webhook APIs and SMTP relays to alert engineers in real-time.
- **Deploy Containerized Monitoring**: Configure multi-container Docker Compose definitions for Prometheus and Alertmanager setups.

---

## 📖 Step-by-Step Implementation Guide

Follow these steps to deploy and run the monitoring stack:

### 1. Scaffolding Configuration
Clone the repository and inspect the configurations:
```bash
git clone https://github.com/Pradeeptalari14/sre-monitoring-system.git
cd sre-monitoring-system
```

### 2. Verify Config Syntax
Check if the Prometheus yaml files are free of syntax errors:
```bash
# Verify prometheus config syntax
docker run --rm -v "$(pwd)/config:/config" prom/prometheus:v2.45.0 promtool check config /config/prometheus.yml

# Verify alert rules syntax
docker run --rm -v "$(pwd)/config:/config" prom/prometheus:v2.45.0 promtool check rules /config/alerts.yml
```

### 3. Start Telemetry Services
Start the monitoring stack via Docker Compose:
```bash
docker compose up -d
```

### 4. Inspect Interfaces
Open the interfaces in your browser:
- **Prometheus Scraper**: `http://localhost:9090` (Check **Status** → **Targets** to confirm endpoints are active).
- **Alertmanager Routing**: `http://localhost:9093` (Check active and silenced alert alarms).

---

## 🔄 Things You Need to Replace (Customization Checklist)

Before deploying, customize these parameters in `config/alertmanager.yml`:
- **Slack Webhook URL**: In `config/alertmanager.yml` (line 20), replace the dummy `api_url` hook address with your actual Slack Incoming Webhook URL.
- **Slack Channel**: In `config/alertmanager.yml` (line 21), update `#sre-alerts` to your team's designated operations channel name.
- **On-Call Email Address**: In `config/alertmanager.yml` (line 28), replace `talaripradeep45@gmail.com` with your team's on-call email list.
- **SMTP Smarthost**: In `config/alertmanager.yml` (line 30), update `smtp.sendgrid.net:587` with your SMTP mail server address.
- **SMTP Credentials**: In `config/alertmanager.yml` (line 32), replace `SMTP_PASSWORD_PLACEHOLDER` with your SMTP account password.

---

## 🛠️ Useful Commands (Project-Specific Reference)

```bash
# Boot up stack in background
docker compose up -d

# View real-time container log stdout
docker compose logs -f

# Check active alert state in Prometheus via curl
curl -s http://localhost:9090/api/v1/alerts | json_pp

# Restart the Prometheus container to reload configuration
docker compose restart prometheus

# Terminate stack services and delete network maps
docker compose down
```

---

## 🔗 References & Guides
- **Portfolio Website**: [talaripradeep.info](https://talaripradeep.info/)
- **DevOps Console Hub**: [talaripradeep.info/tools/](https://talaripradeep.info/tools/)
- **Live Guide**: [talaripradeep.info/tools/monitoring/index.html](https://talaripradeep.info/tools/monitoring/index.html)
