# DevOps Monitoring Stack - FastAPI + Prometheus + Grafana + Alertmanager

Production-ready monitoring and alerting stack using lightweight Docker images.

## Architecture

- **FastAPI App**: Python web service exposing Prometheus metrics
- **Prometheus**: Metrics collection and storage with alert rules
- **Alertmanager**: Alert routing and notification management
- **Grafana**: Metrics visualization and dashboards

## Quick Start

```bash
# Build and start all services
docker-compose up -d --build

# View logs
docker-compose logs -f

# Stop all services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

## Service URLs

- FastAPI App: http://localhost:8000
- FastAPI Metrics: http://localhost:8000/metrics
- Prometheus: http://localhost:9090
- Alertmanager: http://localhost:9093
- Grafana: http://localhost:3000 (admin/admin)

## Testing the Stack

### 1. Verify FastAPI is running
```bash
curl http://localhost:8000/
curl http://localhost:8000/metrics
```

### 2. Trigger errors to test alerting
```bash
# Generate 500 errors
for i in {1..10}; do curl http://localhost:8000/error; done
```

### 3. Check Prometheus targets
Visit http://localhost:9090/targets - all should be "UP"

### 4. Check alerts
Visit http://localhost:9090/alerts - should see alert rules

### 5. Check Alertmanager
Visit http://localhost:9093 - should see alerts when triggered

### 6. View Grafana dashboards
1. Visit http://localhost:3000
2. Login: admin/admin
3. Navigate to Dashboards

## Configuration

### Alertmanager Notifications

Edit `config/alertmanager.yml` to configure:

**Email notifications:**
```yaml
receivers:
  - name: 'email'
    email_configs:
      - to: 'your-email@example.com'
        from: 'alertmanager@example.com'
        smarthost: 'smtp.gmail.com:587'
        auth_username: 'your-email@example.com'
        auth_password: 'your-app-password'
```

**Slack notifications:**
```yaml
receivers:
  - name: 'slack'
    slack_configs:
      - api_url: 'https://hooks.slack.com/services/YOUR/WEBHOOK/URL'
        channel: '#alerts'
```

**Discord notifications:**
```yaml
receivers:
  - name: 'discord'
    webhook_configs:
      - url: 'https://discord.com/api/webhooks/YOUR/WEBHOOK/URL'
```

## Production Improvements

### 1. HTTPS with Nginx
Add nginx service to docker-compose.yml with SSL certificates

### 2. Security
- Change default Grafana password
- Use secrets management for sensitive data
- Enable authentication on Prometheus/Alertmanager
- Use read-only containers where possible

### 3. Scalability
- Use external storage (e.g., Thanos for Prometheus)
- Deploy on Kubernetes for auto-scaling
- Use load balancer for FastAPI instances

### 4. Monitoring
- Add node-exporter for host metrics
- Add cadvisor for container metrics
- Configure retention policies

### 5. Backup
- Regular backup of Grafana dashboards
- Backup Prometheus data directory
- Version control all configurations

## Troubleshooting

**Services not starting:**
```bash
docker-compose logs <service-name>
```

**Prometheus not scraping targets:**
- Check network connectivity: `docker-compose exec prometheus ping fastapi`
- Verify service names in prometheus.yml

**Alerts not firing:**
- Check alert rules: http://localhost:9090/alerts
- Verify Alertmanager config: http://localhost:9093

**Grafana datasource issues:**
- Datasource URL should be: http://prometheus:9090
- Use service name, not localhost
