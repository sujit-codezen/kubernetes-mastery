# Module 24.1 — Logging

🎯 **Learning Objective**
Read container logs, understand centralized logging concepts, and apply the
sidecar logging pattern for workloads with non-standard log output.

---

📖 **Theory**

**kubectl logs** streams a container's stdout/stderr:
```bash
kubectl logs deploy/web
kubectl logs -f deploy/web      # follow
kubectl logs --previous deploy/web  # crashed container
```

**Centralized logging** (concept) ships logs to a store (Loki, Elasticsearch) via
an agent (Fluent Bit, Promtail) so you can search across pods and retain history.

**Log aggregation** correlates logs by labels/pod across the cluster.

**Sidecar logging pattern**: a second container tails a file written by the main
app and re-emits it to stdout so the standard logging pipeline captures it:
```yaml
containers:
  - name: app
    image: app
    volumeMounts: [{ name: logs, mountPath: /var/log/app }]
  - name: log-shipper
    image: busybox
    command: ["sh", "-c", "tail -F /var/log/app/app.log"]
    volumeMounts: [{ name: logs, mountPath: /var/log/app }]
```

💡 **Analogy**
`kubectl logs` is reading one machine's printout. Centralized logging is a shared
filing cabinet for the whole office. The sidecar is a clerk copying a private
note onto the shared board.

---

✍️ **Code Example** — pod with a sidecar logging container:
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: app-with-sidecar
spec:
  volumes:
    - name: logs
      emptyDir: {}
  containers:
    - name: app
      image: busybox
      command: ["sh", "-c", "while true; do echo $(date) info > /var/log/app/app.log; sleep 5; done"]
      volumeMounts:
        - { name: logs, mountPath: /var/log/app }
    - name: log-shipper
      image: busybox
      command: ["sh", "-c", "tail -F /var/log/app/app.log"]
      volumeMounts:
        - { name: logs, mountPath: /var/log/app }
```

🧪 **Exercise**
1. Run `practice/01-logging-practice.sh` to generate and dry-run the manifest.
2. Imagine how Fluent Bit would collect the sidecar's stdout.

---

✅ **Check Your Understanding**
1. What does `kubectl logs --previous` show? (logs from a crashed container)
2. Why use a sidecar for logging? (capture file-based, non-stdout logs)
3. What does a log aggregation system give you? (searchable cross-pod history)

📝 **Teacher's Notes**
Emphasize: apps should log to stdout in Kubernetes; sidecars are a bridge for
legacy apps that only write files. Ask: "Where do logs go after a pod restarts?"

---
⬅️ **Prev:** [23.1 — Monitoring](./../Phase-23-Monitoring/01-monitoring.md)
➡️ **Next:** [25.1 — Helm](./../Phase-25-Helm/01-helm.md)
