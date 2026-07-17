# Module 5.1 — Pods

🎯 **Learning Objective**
Explain the Pod as the smallest deployable unit, its lifecycle, multi-container pods,
init containers, the sidecar pattern, ephemeral containers, and restart policies.

---

📖 **Theory**

A **Pod** wraps one or more containers that share network + storage. It is the
smallest object you deploy (you rarely run bare containers in K8s).

**Lifecycle phases**: `Pending` → `Running` → `Succeeded`/`Failed`. Conditions like
`Ready` tell you if it can serve traffic.

**Multi-container pods** share an IP and can talk over `localhost`. Common patterns:
- **Init containers** — run *to completion* before app containers start (setup/await deps).
- **Sidecar** — a helper container that runs alongside the main app (logging, proxy).
- **Ephemeral containers** — temporary debug containers injected at runtime (`kubectl debug`).

**Restart policies**:
- `Always` (default for workloads) — restart on exit.
- `OnFailure` — restart only if non-zero exit.
- `Never` — don't restart (good for one-shot jobs).

💡 **Analogy**
A Pod is an apartment: one address (IP), shared plumbing (volumes), and one or more
roommates (containers). An init container is the movers who set up before you move in;
a sidecar is a roommate who handles the laundry so you can focus on your job.

---

✍️ **Code Example** — init container + sidecar:
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  initContainers:
    - name: init
      image: busybox
      command: ["sh", "-c", "until nslookup db; do sleep 2; done"]
  containers:
    - name: app
      image: nginx
    - name: sidecar
      image: busybox
      command: ["sh", "-c", "tail -F /var/log/nginx/access.log"]
  restartPolicy: Always
```

🧪 **Exercise**
1. Add a `busybox` sidecar that writes a heartbeat file to a shared emptyDir.
2. Describe how an init container differs from a sidecar (run vs run-to-completion).
3. Run the practice file to generate this pod and dry-run it.

---

✅ **Check Your Understanding**
1. Why is a Pod the smallest deployable unit, not a container?
2. What is the difference between an init container and a sidecar?
3. When would you use an ephemeral container?
4. What does `restartPolicy: Never` imply about the workload?

📝 **Teacher's Notes**
Students picture a Pod = one container. Break that early. Stress init containers
*BLOCK* startup. Sidecars share localhost. Hook: "Your app won't start — where do you
look first?" (init container logs / events.)

---
⬅️ **Prev:** [4.1 — YAML](./../Phase-04-YAML/01-yaml.md)
➡️ **Next:** [6.1 — ReplicaSets](./../Phase-06-ReplicaSets/01-replicasets.md)
