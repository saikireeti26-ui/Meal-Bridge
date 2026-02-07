# ============================================
# Meal Bridge Monitoring & Logging Setup
# ============================================
# Complete guide for production monitoring

## Table of Contents
1. [Application Monitoring](#application-monitoring)
2. [Infrastructure Monitoring](#infrastructure-monitoring)
3. [Log Aggregation](#log-aggregation)
4. [Alerting](#alerting)
5. [Performance Metrics](#performance-metrics)

---

## Application Monitoring

### 1. Application Performance Monitoring (APM)

#### Option A: Sentry (Error Tracking)
```python
# Already configured in settings_production.py
# Create account at https://sentry.io
# Add DSN to .env: SENTRY_DSN=https://...@sentry.io/...

# Test Sentry integration
from django.core.management import call_command
import sentry_sdk
sentry_sdk.capture_exception(Exception("Test error"))
```

#### Option B: New Relic (APM + Monitoring)
```bash
# Install New Relic agent
pip install newrelic>=9.0.0

# Add to requirements_production.txt
newrelic>=9.0.0

# Run with monitoring
newrelic-admin run-program gunicorn \
    --bind 0.0.0.0:8000 \
    foodsave_config.wsgi:application
```

#### Option C: DataDog (Enterprise Solution)
```bash
# Install DataDog agent
pip install datadog

# Configure in settings_production.py
DATADOG_API_KEY = os.getenv('DATADOG_API_KEY')
DATADOG_APP_KEY = os.getenv('DATADOG_APP_KEY')
```

### 2. Custom Application Metrics

```python
# Create deployment/metrics.py

from django.http import JsonResponse
from django.db.models import Count
from django.utils import timezone
from datetime import timedelta

def get_metrics():
    """Gather application metrics"""
    from listings.models import FoodListing
    from orders.models import Order
    from core.models import User
    
    now = timezone.now()
    last_24h = now - timedelta(hours=24)
    
    metrics = {
        'timestamp': now.isoformat(),
        'users': {
            'total': User.objects.count(),
            'active_24h': User.objects.filter(last_login__gte=last_24h).count(),
        },
        'listings': {
            'total': FoodListing.objects.count(),
            'available': FoodListing.objects.filter(status='available').count(),
            'created_24h': FoodListing.objects.filter(created_at__gte=last_24h).count(),
        },
        'orders': {
            'total': Order.objects.count(),
            'completed_24h': Order.objects.filter(
                payment_status='completed',
                created_at__gte=last_24h
            ).count(),
        }
    }
    
    return metrics

# Add endpoint in core/urls.py
def metrics_endpoint(request):
    from .metrics import get_metrics
    return JsonResponse(get_metrics())
```

---

## Infrastructure Monitoring

### 1. Prometheus + Grafana Stack

#### Docker Compose Addition
```yaml
prometheus:
  image: prom/prometheus:latest
  volumes:
    - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
    - prometheus_data:/prometheus
  ports:
    - "9090:9090"
  command:
    - '--config.file=/etc/prometheus/prometheus.yml'
    - '--storage.tsdb.path=/prometheus'
  networks:
    - meal_bridge_network

grafana:
  image: grafana/grafana:latest
  environment:
    - GF_SECURITY_ADMIN_PASSWORD=admin
  volumes:
    - grafana_data:/var/lib/grafana
  ports:
    - "3000:3000"
  depends_on:
    - prometheus
  networks:
    - meal_bridge_network
```

#### Prometheus Configuration
```yaml
# monitoring/prometheus.yml

global:
  scrape_interval: 15s
  evaluation_interval: 15s

scrape_configs:
  - job_name: 'django'
    static_configs:
      - targets: ['localhost:8000']
    metrics_path: '/metrics/'

  - job_name: 'postgres'
    static_configs:
      - targets: ['localhost:9187']

  - job_name: 'redis'
    static_configs:
      - targets: ['localhost:9121']

  - job_name: 'nginx'
    static_configs:
      - targets: ['localhost:9113']
```

### 2. Node Exporter (System Metrics)
```bash
# Install node exporter for system metrics
sudo useradd --no-create-home --shell /bin/false node_exporter
cd /tmp
wget https://github.com/prometheus/node_exporter/releases/download/v1.7.0/node_exporter-1.7.0.linux-amd64.tar.gz
tar -xzf node_exporter-1.7.0.linux-amd64.tar.gz
sudo cp node_exporter-1.7.0.linux-amd64/node_exporter /usr/local/bin/

# Create systemd service
sudo nano /etc/systemd/system/node_exporter.service
```

Content:
```ini
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter

[Install]
WantedBy=multi-user.target
```

```bash
# Start service
sudo systemctl daemon-reload
sudo systemctl start node_exporter
sudo systemctl enable node_exporter
```

---

## Log Aggregation

### 1. ELK Stack (Elasticsearch, Logstash, Kibana)

#### Docker Compose
```yaml
elasticsearch:
  image: docker.elastic.co/elasticsearch/elasticsearch:8.11.0
  environment:
    - discovery.type=single-node
    - xpack.security.enabled=false
  volumes:
    - elasticsearch_data:/usr/share/elasticsearch/data
  ports:
    - "9200:9200"
  networks:
    - meal_bridge_network

logstash:
  image: docker.elastic.co/logstash/logstash:8.11.0
  volumes:
    - ./monitoring/logstash.conf:/usr/share/logstash/pipeline/logstash.conf
  ports:
    - "5000:5000"
  depends_on:
    - elasticsearch
  networks:
    - meal_bridge_network

kibana:
  image: docker.elastic.co/kibana/kibana:8.11.0
  ports:
    - "5601:5601"
  depends_on:
    - elasticsearch
  networks:
    - meal_bridge_network
```

#### Logstash Config
```
# monitoring/logstash.conf

input {
  tcp {
    port => 5000
    codec => json
  }
  file {
    path => "/app/logs/meal_bridge.log"
    start_position => "beginning"
  }
}

filter {
  mutate {
    add_field => { "[@metadata][index_name]" => "meal-bridge-%{+YYYY.MM.dd}" }
  }
}

output {
  elasticsearch {
    hosts => ["elasticsearch:9200"]
    index => "%{[@metadata][index_name]}"
  }
}
```

### 2. Loki + Promtail (Lightweight Alternative)

```yaml
# Docker Compose
loki:
  image: grafana/loki:latest
  ports:
    - "3100:3100"
  volumes:
    - loki_data:/loki
  networks:
    - meal_bridge_network

promtail:
  image: grafana/promtail:latest
  volumes:
    - /app/logs:/var/log/app
    - ./monitoring/promtail-config.yaml:/etc/promtail/config.yaml
  command: -config.file=/etc/promtail/config.yaml
  networks:
    - meal_bridge_network
```

---

## Alerting

### 1. Alertmanager Rules

```yaml
# monitoring/prometheus-rules.yml

groups:
  - name: meal_bridge_alerts
    interval: 30s
    rules:
      # High error rate
      - alert: HighErrorRate
        expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
        for: 5m
        annotations:
          summary: "High error rate detected"

      # High latency
      - alert: HighLatency
        expr: histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m])) > 1
        for: 5m
        annotations:
          summary: "High request latency detected"

      # Database connection pool exhausted
      - alert: DBConnectionPoolExhausted
        expr: postgresql_stat_activity_count > 90
        for: 5m
        annotations:
          summary: "Database connection pool is near capacity"

      # Disk space low
      - alert: DiskSpaceLow
        expr: node_filesystem_avail_bytes{mountpoint="/"} / node_filesystem_size_bytes{mountpoint="/"} < 0.1
        for: 5m
        annotations:
          summary: "Disk space is below 10%"

      # Memory usage high
      - alert: MemoryUsageHigh
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) > 0.85
        for: 5m
        annotations:
          summary: "Memory usage is above 85%"
```

### 2. Slack Notifications

```yaml
# monitoring/alertmanager.yml

global:
  resolve_timeout: 5m

route:
  receiver: 'slack'
  group_by: ['alertname']
  group_wait: 10s
  group_interval: 10s
  repeat_interval: 12h

receivers:
  - name: 'slack'
    slack_configs:
      - api_url: 'https://hooks.slack.com/services/YOUR/WEBHOOK/URL'
        channel: '#alerts'
        title: 'Meal Bridge Alert'
        text: '{{ range .Alerts }}{{ .Annotations.summary }}{{ end }}'
        send_resolved: true
```

### 3. Email Alerts

```python
# settings_production.py (already partially configured)

ADMINS = [
    ('Admin Name', 'admin@mealbridge.com'),
]

MANAGERS = ADMINS

EMAIL_BACKEND = 'django.core.mail.backends.smtp.EmailBackend'
```

---

## Performance Metrics

### 1. Key Metrics to Monitor

```
Application Metrics:
- Request count (total, by endpoint, by status code)
- Response time (p50, p95, p99)
- Error rate
- Active users
- Database query time
- Cache hit ratio
- Task queue depth (Celery)

Infrastructure Metrics:
- CPU usage
- Memory usage
- Disk I/O
- Network I/O
- Database connections
- Redis memory usage
- Nginx worker processes

Business Metrics:
- Listings created (daily, hourly)
- Orders created (daily, hourly)
- Total food donated (kg)
- Active donors
- Active recipients
```

### 2. Grafana Dashboard Query Examples

```
# Request Rate (requests per second)
rate(http_requests_total[5m])

# Error Rate
rate(http_requests_total{status=~"5.."}[5m]) / rate(http_requests_total[5m])

# P95 Latency
histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))

# Memory Usage %
(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100

# Disk Usage %
(1 - (node_filesystem_avail_bytes / node_filesystem_size_bytes)) * 100
```

### 3. Django Debug Toolbar (Development Only)

```python
# settings.py (development only)

if DEBUG:
    INSTALLED_APPS += ['debug_toolbar']
    MIDDLEWARE += ['debug_toolbar.middleware.DebugToolbarMiddleware']
    INTERNAL_IPS = ['127.0.0.1']
```

---

## Checklist

- [ ] Setup Error Tracking (Sentry)
- [ ] Configure Prometheus + Grafana
- [ ] Deploy log aggregation (ELK or Loki)
- [ ] Setup alerting rules
- [ ] Configure Slack/Email notifications
- [ ] Create dashboards for key metrics
- [ ] Setup health check endpoints
- [ ] Configure log rotation
- [ ] Document metrics and thresholds
- [ ] Setup on-call rotation
- [ ] Conduct incident drills

---

**Last Updated:** 2025-02
