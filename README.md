# Grafana Monitoring Stack

A complete monitoring and alerting solution using Grafana, Prometheus, Loki, and AlertManager. This project provides real-time system monitoring, log aggregation, and customizable alerting without Wazuh dependencies.

## 🏗️ Architecture

### Components

- **Grafana** (Port 3000): Visualization and dashboards
- **Prometheus** (Port 9090): Metrics collection and alerting
- **Loki** (Port 3100): Log aggregation
- **Promtail**: Log shipping agent
- **Node Exporter** (Port 9100): System metrics
- **AlertManager** (Port 9093): Alert routing and management

### Data Flow

```
System Metrics → Node Exporter → Prometheus → Grafana
Application Logs → Promtail → Loki → Grafana
Alerts → Prometheus/Loki → AlertManager → Notifications
```

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose
- At least 2GB RAM available
- macOS, Linux, or Windows with WSL2

### Setup

```bash
# Clone or navigate to the project directory
cd ~/grafana-monitoring

# Run setup script
./scripts/setup.sh

# Start generating test logs (in separate terminals)
cd scripts
./generate_security_logs.sh &
./generate_app_logs.sh &
```

### Access

- **Grafana**: http://localhost:3000
  - Username: `admin`
  - Password: `admin` (you'll be prompted to change on first login)
- **Prometheus**: http://localhost:9090
- **AlertManager**: http://localhost:9093

## 📊 Dashboards

### System Monitoring Dashboard

Pre-configured dashboard showing:
- CPU usage with alerting thresholds
- Memory usage tracking
- Disk space monitoring
- Active alerts visualization
- Real-time metrics

Access: Grafana → Dashboards → System Monitoring Dashboard

## 🔔 Alerts

### System Alerts

| Alert | Threshold | Severity |
|-------|-----------|----------|
| High CPU Usage | >80% for 2 minutes | Warning |
| High Memory Usage | >85% for 2 minutes | Warning |
| Low Disk Space | <20% available | Critical |
| Instance Down | Service unavailable for 1 minute | Critical |

### Custom Alerts

You can add custom alerts by editing:
- Prometheus metrics: `config/prometheus/alerts.yml`
- Loki log-based alerts: Configure in Grafana UI

## 📁 Project Structure

```
grafana-monitoring/
├── docker-compose.yml              # Service orchestration
├── README.md                       # This file
├── config/
│   ├── grafana/
│   │   └── provisioning/
│   │       ├── datasources/        # Auto-configured data sources
│   │       └── dashboards/         # Dashboard provisioning
│   ├── prometheus/
│   │   ├── prometheus.yml          # Prometheus configuration
│   │   ├── alerts.yml              # Alert rules
│   │   └── alertmanager.yml        # Alert routing config
│   ├── loki/
│   │   └── loki-config.yml         # Loki configuration
│   └── promtail/
│       └── promtail-config.yml     # Log shipping config
├── dashboards/
│   └── system-monitoring.json      # Pre-built dashboards
├── scripts/
│   ├── setup.sh                    # Initial setup script
│   ├── generate_security_logs.sh   # Security event simulator
│   └── generate_app_logs.sh        # Application log simulator
└── logs/                           # Generated log files
```

## 🛠️ Configuration

### Adding Custom Metrics

1. Add your application as a scrape target in `config/prometheus/prometheus.yml`:

```yaml
scrape_configs:
  - job_name: 'my-app'
    static_configs:
      - targets: ['my-app:8080']
```

2. Restart Prometheus: `docker-compose restart prometheus`

### Creating Custom Alerts

Edit `config/prometheus/alerts.yml`:

```yaml
groups:
  - name: custom_alerts
    interval: 30s
    rules:
      - alert: MyCustomAlert
        expr: my_metric > 100
        for: 5m
        labels:
          severity: warning
        annotations:
          summary: "Custom alert triggered"
```

### Adding Log Sources

Edit `config/promtail/promtail-config.yml`:

```yaml
scrape_configs:
  - job_name: my-logs
    static_configs:
      - targets:
          - localhost
        labels:
          job: my-application
          __path__: /path/to/logs/*.log
```

## 📝 Log Generation

Two sample log generators are provided:

### Security Logs

Generates simulated security events:
- SSH login attempts (failed/successful)
- Sudo attempts
- Port scans
- File access events
- Brute force patterns

```bash
cd scripts
./generate_security_logs.sh
```

### Application Logs

Generates simulated API requests:
- Various endpoints
- Different status codes (200, 4xx, 5xx)
- Response times

```bash
cd scripts
./generate_app_logs.sh
```

## 🔍 Querying Data

### Prometheus Queries (PromQL)

Common queries:
```promql
# CPU usage
100 - (avg by(instance) (irate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

# Memory usage
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# Active alerts
ALERTS{alertstate="firing"}
```

### Loki Queries (LogQL)

Common queries:
```logql
# All security logs
{job="security"}

# Failed login attempts
{job="security"} |= "failed login"

# Error level logs
{job="application"} | json | level="ERROR"

# Rate of errors
rate({job="application"} |= "ERROR" [5m])
```

## 🚨 Alert Notifications

### Configure Slack Notifications

Edit `config/prometheus/alertmanager.yml`:

```yaml
receivers:
  - name: 'slack-notifications'
    slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#alerts'
        title: 'Alert: {{ .GroupLabels.alertname }}'
```

### Configure Email Notifications

```yaml
receivers:
  - name: 'email-notifications'
    email_configs:
      - to: 'alerts@example.com'
        from: 'monitoring@example.com'
        smarthost: 'smtp.gmail.com:587'
        auth_username: 'your-email@gmail.com'
        auth_password: 'your-app-password'
```

## 🐛 Troubleshooting

### Services Not Starting

```bash
# Check service status
docker-compose ps

# View logs for specific service
docker-compose logs grafana
docker-compose logs prometheus
docker-compose logs loki

# Restart all services
docker-compose restart
```

### Grafana Can't Connect to Data Sources

```bash
# Check if Prometheus is accessible from Grafana container
docker-compose exec grafana curl http://prometheus:9090/-/healthy

# Check if Loki is accessible
docker-compose exec grafana curl http://loki:3100/ready
```

### No Metrics Showing

```bash
# Verify Prometheus targets
# Open http://localhost:9090/targets in browser

# Check if node-exporter is running
docker-compose ps node-exporter

# Restart Prometheus
docker-compose restart prometheus
```

### Logs Not Appearing

```bash
# Check Promtail status
docker-compose logs promtail

# Verify log files exist
ls -la logs/

# Check Promtail targets
# Open http://localhost:9080/targets in browser
```

## 📊 Creating Custom Dashboards

1. Access Grafana at http://localhost:3000
2. Navigate to Dashboards → New Dashboard
3. Add panels with queries:
   - For metrics: Select Prometheus as data source
   - For logs: Select Loki as data source
4. Save dashboard
5. Export JSON for version control

## 🔧 Management Commands

```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Stop and remove all data
docker-compose down -v

# View real-time logs
docker-compose logs -f

# Check resource usage
docker stats

# Restart specific service
docker-compose restart grafana

# Access container shell
docker-compose exec prometheus sh
```

## 📈 Performance Tuning

### Prometheus

Adjust retention in `config/prometheus/prometheus.yml`:
```yaml
storage:
  tsdb:
    retention.time: 15d  # Default: 15 days
    retention.size: 5GB  # Limit storage
```

### Loki

Adjust retention in `config/loki/loki-config.yml`:
```yaml
limits_config:
  retention_period: 744h  # 31 days
```

## 🔒 Security Considerations

For production use:
- Change default Grafana password immediately
- Enable authentication on Prometheus and AlertManager
- Use HTTPS with proper certificates
- Restrict network access with firewall rules
- Use secrets management for sensitive configurations
- Enable Grafana's RBAC for multi-user access

## 🆘 Common Issues

### Port Already in Use

If ports 3000, 9090, or 3100 are in use, edit `docker-compose.yml`:
```yaml
ports:
  - "3001:3000"  # Change external port
```

### High Memory Usage

Reduce scrape intervals and retention periods in configuration files.

### Container Fails to Start

```bash
# Check container logs
docker-compose logs [service-name]

# Verify configuration syntax
docker-compose config
```

## 📚 Additional Resources

- [Grafana Documentation](https://grafana.com/docs/)
- [Prometheus Documentation](https://prometheus.io/docs/)
- [Loki Documentation](https://grafana.com/docs/loki/)
- [PromQL Basics](https://prometheus.io/docs/prometheus/latest/querying/basics/)
- [LogQL Basics](https://grafana.com/docs/loki/latest/logql/)

## 🤝 Contributing

Feel free to customize and extend this monitoring stack:
- Add more dashboards
- Create new alert rules
- Integrate additional data sources
- Implement custom log parsers

## 📄 License

This project is provided as-is for educational and development purposes.
