# Module 17.1 — Health Checks

🎯 **Learning Objective**
Keep your applications reliable by configuring Kubernetes **probes** — liveness,
readiness, and startup — so the cluster can detect and recover from bad Pods.

---

📖 **Theory**

Kubernetes can't tell if your app is *actually* healthy just because the container
is running. **Probes** let the app report its own state. Three kinds:

- **livenessProbe** — "Am I alive?" If it fails, kubelet **restarts** the container.
  Use it to recover from deadlocks.
- **readinessProbe** — "Can I serve traffic?" If it fails, the Pod is removed from
  Service endpoints (no traffic) but NOT restarted. Use it during slow startup or
  temporary overload.
- **startupProbe** — "Have I finished booting?" It runs first; only after it
  succeeds do liveness/readiness probes start. Protects slow-starting apps from being
  killed too early.

Each probe can use `httpGet`, `tcpSocket`, or `exec`. You tune them with
`initialDelaySeconds`, `periodSeconds`, `failureThreshold`, etc.

💡 **Analogy**
Liveness = "is the chef conscious?" (restart if not). Readiness = "is the kitchen
ready to take orders?" (stop sending customers if not). Startup = "has the oven
finished preheating?" (don't judge the chef until then).

---

✍️ **Code Example** — Deployment with all three probe types:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata: { name: web }
spec:
  replicas: 2
  selector: { matchLabels: { app: web } }
  template:
    metadata: { labels: { app: web } }
    spec:
      containers:
        - name: web
          image: nginx:1.27
          ports: [{ containerPort: 80 }]
          startupProbe:                 # exec: wait until ready file exists
            exec: { command: ["test", "-f", "/tmp/started"] }
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:                # httpGet: expect 200 on /healthz
            httpGet: { path: /healthz, port: 80 }
            periodSeconds: 10
          readinessProbe:               # tcpSocket: port must accept connections
            tcpSocket: { port: 80 }
            periodSeconds: 5
```

🧪 **Exercise**
1. Apply the Deployment above.
2. `kubectl get pods` and watch them become `Ready` once the readiness probe passes.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. Which probe restarts a container when it fails? (livenessProbe)
2. Which probe removes a Pod from Service endpoints without restarting it? (readinessProbe)
3. Why use a startupProbe? (protect slow boots from premature liveness kills)
4. Name the three probe mechanisms. (`httpGet`, `tcpSocket`, `exec`)

📝 **Teacher's Notes**
The classic mistake: using liveness where readiness belongs, causing restarts during
normal slow starts. Teach "liveness = recover from hang, readiness = gate traffic."
Use `exec` for apps without an HTTP endpoint. Show `kubectl describe pod` events to
see probe failures.

---
⬅️ **Prev:** [16.1 — Networking](./../Phase-16-Networking/01-networking.md)
➡️ **Next:** [18.1 — Scaling](./../Phase-18-Scaling/01-scaling.md)
