# Module 18.1 — Scaling Workloads

🎯 **Learning Objective**
Scale workloads manually and understand the autoscaling options Kubernetes offers
(HPA, VPA, Cluster Autoscaler) for both pods and nodes.

---

📖 **Theory**

**Manual scaling** changes the number of pod replicas a Deployment runs:
```bash
kubectl scale deployment/web --replicas=5
```
The ReplicaSet controller then reconciles actual pods toward the desired count.

**Horizontal Pod Autoscaler (HPA)** automatically adjusts replicas based on a
metric (most commonly CPU utilization):
```bash
kubectl autoscale deployment/web --cpu-percent=50 --min=2 --max=10
```
The HPA controller reads metrics from the **Metrics Server** and adds/removes
pods to keep average CPU near the target.

**Vertical Pod Autoscaler (VPA)** (concept) recommends or applies changes to a
pod's CPU/memory *requests and limits* — scaling "up" instead of "out".

**Cluster Autoscaler** (concept) watches for pods that cannot be scheduled and
adds nodes to the node pool; it removes empty nodes when demand drops.

💡 **Analogy**
Manual scaling is you adding chairs to a room. HPA is a host who adds chairs as
guests arrive. VPA gives each guest a bigger chair. Cluster Autoscaler builds a
new room when all rooms are full.

---

✍️ **Code Example** — a Deployment + HPA (CPU target 50%):
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels: { app: web }
  template:
    metadata:
      labels: { app: web }
    spec:
      containers:
        - name: web
          image: nginx
          resources:
            requests: { cpu: "100m", memory: "64Mi" }
            limits:   { cpu: "200m", memory: "128Mi" }
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 50
```

🧪 **Exercise**
1. Run `practice/01-scaling-practice.sh` to generate and dry-run the manifest.
2. Try `kubectl scale deployment/web --replicas=3` against a live cluster.

---

✅ **Check Your Understanding**
1. What does `kubectl scale` change? (the desired replica count)
2. What metric does the example HPA use? (average CPU utilization at 50%)
3. What does the Cluster Autoscaler add when pods can't schedule? (nodes)

📝 **Teacher's Notes**
Students often confuse HPA (more pods) with VPA (bigger pods). Stress that HPA
needs resource *requests* set or it cannot compute utilization. Ask: "When would
you prefer scaling up vs out?"

---
⬅️ **Prev:** [17.1 — Health Checks](./../Phase-17-Health-Checks/01-health-checks.md)
➡️ **Next:** [19.1 — Jobs](./../Phase-19-Jobs/01-jobs.md)
