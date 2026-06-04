# SRE Telemetry & Monitoring Observability Stack

An operational SRE monitoring setup utilizing Prometheus scraper instances, Alertmanager routing targets, and customized metric collectors designed to guarantee cloud environment reliability.

## 🔭 Architecture Design

- **Prometheus Scraper**: Queries physical node endpoints (`node-exporter`) and active Kubernetes namespaces on EKS dynamically using service discovery annotations.
- **Alertmanager Routing**: Evaluates system health metrics against alert thresholds. Alerts with `critical` severity route instantly to Email/SMS pagers, while `warning` alerts stream to the Slack channel `#sre-alerts`.
- **Collector Exporters**: Scripts in `scripts/` configure node-exporters to track local CPU usage, partition storage health, and systemd service availability status.

## 📦 Directory Structure

```
.
├── config/
│   ├── prometheus.yml   # Prometheus scraper and target mapping rules
│   ├── alerts.yml       # Prometheus alert thresholds definition
│   ├── alertmanager.yml # Routing rules and notification receivers
│   ├── services.conf    # Targets for service monitor script
│   ├── thresholds.conf  # Disk/CPU metric warn thresholds
│   └── websites.conf    # Target websites list for HTTP probe
├── scripts/
│   ├── main-monitor.sh     # Orchestrates monitor shell execution
│   ├── monitor-cpu.sh      # Tracks CPU load logs
│   ├── monitor-disk.sh     # Tracks disk mount status
│   └── monitor-services.sh # Checks active systemd service states
├── .gitignore           # File exclusion mappings
└── README.md            # SRE stack documentation
```

## ⚙️ Local Launch & Deployment

### Prerequisites

- [Docker & Docker Compose](https://www.docker.com/) installed.

### Run with Docker Compose

Create a `docker-compose.yml` file in the root directory:

```yaml
version: '3.8'

services:
  prometheus:
    image: prom/prometheus:v2.45.0
    container_name: prometheus
    volumes:
      - ./config/prometheus.yml:/etc/prometheus/prometheus.yml
      - ./config/alerts.yml:/etc/prometheus/alerts.yml
    ports:
      - "9090:9090"
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'

  alertmanager:
    image: prom/alertmanager:v0.25.0
    container_name: alertmanager
    volumes:
      - ./config/alertmanager.yml:/etc/alertmanager/alertmanager.yml
    ports:
      - "9093:9093"
    command:
      - '--config.file=/etc/alertmanager/alertmanager.yml'

  node-exporter:
    image: prom/node-exporter:v1.6.0
    container_name: node-exporter
    ports:
      - "9100:9100"
```

Start the containers:
```bash
docker compose up -d
```

Access dashboards:
- **Prometheus console**: `http://localhost:9090`
- **Alertmanager alerts**: `http://localhost:9093`

## 📜 License

This project is licensed under the MIT License.
