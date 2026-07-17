# Module 22.1 — Resource Management

🎯 **Learning Objective**
Set CPU/memory requests and limits, understand QoS classes, and constrain
namespace usage with ResourceQuotas and LimitRanges.

---

📖 **Theory**

**Requests** guarantee a minimum amount of a resource; the scheduler uses them to
place pods. **Limits** cap maximum usage; the kubelet throttles CPU or OOM-kills
a pod that exceeds memory.

**QoS classes** (best-effort → guaranteed) determine eviction priority:
- *Guaranteed*: requests == limits for all containers.
- *Burstable*: requests < limits.
- *BestEffort*: no requests/limits (first to be evicted).

**LimitRange** sets default and max/min requests/limits per namespace.
**ResourceQuota** caps total resource consumption and object counts per namespace:
```yaml
spec:
  hard:
    requests.cpu: "2"
    limits.memory: 1Gi
```

💡 **Analogy**
Requests are your reserved seat at a restaurant; limits are the max you're allowed
to order. ResourceQuota is the restaurant's total budget for the whole party.

---

✍️ **Code Example** — Namespace + LimitRange + ResourceQuota + pod:
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: team-a
---
apiVersion: v1
kind: LimitRange
metadata:
  name: limits
  namespace: team-a
spec:
  limits:
    - type: Container
      default:
        cpu: "200m"
        memory: "256Mi"
      defaultRequest:
        cpu: "100m"
        memory: "128Mi"
---
apiVersion: v1
kind: ResourceQuota
metadata:
  name: quota
  namespace: team-a
spec:
  hard:
    requests.cpu: "2"
    limits.memory: 1Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: team-a
spec:
  containers:
    - name: app
      image: nginx
      resources:
        requests: { cpu: "100m", memory: "128Mi" }
        limits:   { cpu: "200m", memory: "256Mi" }
```

🧪 **Exercise**
1. Run `practice/01-resource-management-practice.sh` to generate and dry-run.
2. Identify the QoS class this pod gets (Burstable).

---

✅ **Check Your Understanding**
1. What happens if a pod exceeds its memory limit? (OOM-killed)
2. Which QoS class is evicted first? (BestEffort)
3. What does ResourceQuota constrain? (total resources/objects in a namespace)

📝 **Teacher's Notes**
Always set requests so the scheduler can place pods well. Without limits, a pod
can starve neighbors. Ask: "Why is Guaranteed QoS more stable?"

---
⬅️ **Prev:** [21.1 — Security](./../Phase-21-Security/01-security.md)
➡️ **Next:** [23.1 — Monitoring](./../Phase-23-Monitoring/01-monitoring.md)
