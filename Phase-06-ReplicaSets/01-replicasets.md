# Module 6.1 — ReplicaSets

🎯 **Learning Objective**
Use a ReplicaSet to keep a fixed number of Pod replicas running, understand
self-healing, and scale the set up or down.

---

📖 **Theory**

A **ReplicaSet (RS)** ensures that a specified number of **replicas** of a Pod
template are running at any time. If a Pod dies, the RS creates a new one
(**self-healing**). If there are too many, it deletes extras.

The RS finds its Pods via a **selector** (label match) and manages any Pod whose
labels match — even ones you created by hand. The `template` defines the Pod spec.

```yaml
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: web
spec:
  replicas: 3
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
          image: nginx
```

**Scaling**: `kubectl scale rs web --replicas=5` (or edit the manifest and re-apply).

💡 **Analogy**
A ReplicaSet is a shift manager who was told "always have 3 cashiers." If one calls
in sick, they hire a replacement; if a 4th shows up, they send them home. The label
selector is the uniform that identifies "these are MY cashiers."

---

✍️ **Code Example** — scale and inspect:
```bash
kubectl apply -f rs.yaml
kubectl scale rs web --replicas=5      # scale up
kubectl get rs web -o wide             # see desired/actual/current
kubectl delete pod web-xxxxx           # watch a replacement appear
```

🧪 **Exercise**
1. Apply the RS, then delete one Pod and watch it get recreated.
2. Scale to 0 and back to 3 — observe the reconciliation loop.
3. Run the practice file to generate an RS manifest and dry-run it.

---

✅ **Check Your Understanding**
1. How does a ReplicaSet achieve self-healing?
2. What connects a ReplicaSet to the Pods it manages?
3. What happens if you manually create a Pod matching the selector?
4. How do you scale a ReplicaSet imperatively?

📝 **Teacher's Notes**
Note: you rarely create ReplicaSets directly — Deployments manage them (next phase).
But understanding RS is key to understanding Deployments. Hook: "Why labels, not names,
for matching?" (names are unique/volatile; labels express intent.)

---
⬅️ **Prev:** [5.1 — Pods](./../Phase-05-Pods/01-pods.md)
➡️ **Next:** [7.1 — Deployments](./../Phase-07-Deployments/01-deployments.md)
