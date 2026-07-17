# Module 7.1 — Deployments

🎯 **Learning Objective**
Manage stateless apps with Deployments: rolling updates, the Recreate strategy,
rollbacks, revision history, and pause/resume.

---

📖 **Theory**

A **Deployment** is a higher-level controller that manages a **ReplicaSet** (which
manages Pods). It gives you declarative updates and a safe rollout story.

**Strategies**:
- `RollingUpdate` (default) — gradually swap old pods for new (zero downtime).
- `Recreate` — kill all old, then start new (simple, brief downtime).

**Rollouts & history**:
- `kubectl rollout status deployment/web` — watch progress.
- `kubectl rollout history deployment/web` — list revisions.
- `kubectl rollout undo deployment/web` — roll back to previous.
- `kubectl rollout pause/ resume` — freeze/unfreeze a rollout (e.g. canary tuning).

A new Pod template change creates a new ReplicaSet; the Deployment shifts traffic
between the old and new RS during a rolling update.

💡 **Analogy**
A Deployment is a restaurant's head chef with a recipe book (revisions). For a new
dish (image version), they phase it in table by table (RollingUpdate) instead of
clearing the whole floor. If guests hate it, they flip back to the previous recipe
(rollback) — no drama.

---

✍️ **Code Example** — a Deployment with a rolling update:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx:1.27
```

🧪 **Exercise**
1. Apply it, then change the image tag and re-apply to watch a rolling update.
2. Run `kubectl rollout undo deployment/web` to roll back.
3. Run the practice file to generate a Deployment and dry-run it.

---

✅ **Check Your Understanding**
1. What does a Deployment manage that a ReplicaSet does not?
2. When would you choose `Recreate` over `RollingUpdate`?
3. How do you roll back a bad deployment?
4. What do `pause` and `resume` let you do mid-rollout?

📝 **Teacher's Notes**
The ReplicaSet-under-Deployment relationship confuses people — show `kubectl get rs`
after an update (you'll see two RS, one old scaling down). Hook: "Why zero-downtime if
you only have 1 replica?" (you can't with RollingUpdate + maxUnavailable 0 — mention
readiness probes matter.)

---
⬅️ **Prev:** [6.1 — ReplicaSets](./../Phase-06-ReplicaSets/01-replicasets.md)
➡️ **Next:** [8.1 — Services](./../Phase-08-Services/01-services.md)
