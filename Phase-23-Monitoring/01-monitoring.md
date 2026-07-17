# Module 23.1 — Monitoring

🎯 **Learning Objective**
Observe cluster health and resource usage with the Metrics Server, and understand
Prometheus/Grafana and the role of logs, events, and health monitoring.

---

📖 **Theory**

**Metrics Server** is a lightweight, in-memory collector that powers `kubectl top`:
```bash
kubectl top nodes
kubectl top pods
```
It is required for HPA to function.

**Prometheus** (overview) scrapes metrics from endpoints and stores them in a
time-series database; **Grafana** (overview) visualizes them with dashboards.

**Logs** and **events** are the first place to look when something breaks:
```bash
kubectl logs deploy/web
kubectl get events --sort-by=.lastTimestamp
```

**Health monitoring** combines liveness/readiness probes (Phase 17) with metrics
to alert before users notice.

💡 **Analogy**
Metrics Server is the clinic's scale + thermometer (quick vitals). Prometheus is
the full medical record over time; Grafana is the chart your doctor shows you.

---

✍️ **Code Example** — Deployment + Service exposing a metrics port:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exporter
spec:
  replicas: 1
  selector:
    matchLabels: { app: exporter }
  template:
    metadata:
      labels: { app: exporter }
    spec:
      containers:
        - name: exporter
          image: nginx
          ports:
            - containerPort: 80
              name: http
---
apiVersion: v1
kind: Service
metadata:
  name: exporter
spec:
  selector:
    matchLabels: { app: exporter }
  ports:
    - port: 80
      targetPort: http
```

🧪 **Exercise**
1. Run `practice/01-monitoring-practice.sh` to generate and dry-run the manifests.
2. If a cluster is available, try `kubectl top pods`.

---

✅ **Check Your Understanding**
1. What does `kubectl top pods` depend on? (Metrics Server)
2. What is Prometheus's role? (scrape + store metrics)
3. Where do you look first when something breaks? (logs and events)

📝 **Teacher's Notes**
Make clear Metrics Server ≠ Prometheus; the former is for autoscaling/vitals, the
latter for full observability. Ask: "Why watch both metrics and logs?"

---
⬅️ **Prev:** [22.1 — Resource Management](./../Phase-22-Resource-Management/01-resource-management.md)
➡️ **Next:** [24.1 — Logging](./../Phase-24-Logging/01-logging.md)
