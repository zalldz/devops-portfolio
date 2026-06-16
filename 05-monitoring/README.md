# 05 — Monitoring & Observability

> **Prometheus, Grafana, Loki** — if you can't measure it, you can't improve it.

---

## 📋 Topics Covered

### Prometheus
- Metrics collection & storage
- PromQL query language
- Service discovery
- AlertManager integration

### Grafana
- Dashboard design
- Data source provisioning
- Alerting rules
- Panel types & visualization

### Loki + Promtail
- Log aggregation
- LogQL query language
- Label-based indexing

---

## 🏗️ Projects

### Monitoring Stack (`docker-compose.monitoring.yml`)
Complete monitoring stack:
- **Prometheus** — metrics collection
- **Grafana** — dashboards & alerting
- **Loki** — log aggregation
- **Promtail** — log shipping
- **AlertManager** → Telegram webhook
- **node_exporter** — host metrics

### Pre-configured
- Prometheus scrape config for node_exporter + self
- Grafana auto-provisioned with Prometheus + Loki datasources
- Sample alert rules: high CPU, disk full, service down
- AlertManager → Telegram notifications

---

## 📚 Resources

- [Prometheus Docs](https://prometheus.io/docs/)
- [Grafana Docs](https://grafana.com/docs/)
- [Loki Docs](https://grafana.com/docs/loki/latest/)
- [Awesome Prometheus](https://github.com/roaldnefs/awesome-prometheus)
