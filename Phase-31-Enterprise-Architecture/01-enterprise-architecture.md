# Module 31.1 — Enterprise Architecture on Kubernetes

🎯 **Learning Objective**
Design production-grade clusters for real systems (CRM, ERP, Hotel Booking, Sports, AI SaaS,
Banking, E-commerce, Multi-Tenant SaaS) using ingress, services, configmaps, secrets,
monitoring, and autoscaling.

---

📖 **Theory**

Enterprise designs use **namespaces** to isolate tenants/products, **ConfigMaps/Secrets**
for config, and **Ingress** for external routing. Scale with the **HorizontalPodAutoscaler**
(HPA) on CPU or custom metrics. Add **monitoring** (Prometheus/Grafana) and **logging**
(EFK/Loki).

A single e-commerce design covers: storefront + API + cart + DB + cache, each its own
Deployment/Service, all under one Namespace, fronted by Ingress, autoscaled by HPA.
Multi-tenant SaaS adds per-tenant namespaces and network policies.

💡 **Analogy**
An enterprise cluster is a skyscraper: namespaces are floors, Deployments are rooms, Ingress
is the front desk, HPA is the elevator adding capacity at rush hour, and monitoring is the
building's security cameras.

---

✍️ **Code Example**

An HPA scaling on CPU:

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: { name: storefront-hpa }
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: storefront
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
```

🧪 **Exercise**
1. Run the practice file to generate a complete e-commerce stack (Namespace + ConfigMap +
   Secret + Deployments + Services + Ingress + HPA).
2. Dry-run validate all manifests.
3. Add a network policy restricting the cart service to only talk to the API.

---

✅ **Check Your Understanding**
1. What isolates tenants in a shared cluster? (Namespaces + NetworkPolicies)
2. What triggers an HPA to scale? (CPU/custom metric thresholds)
3. Why separate ConfigMap from Secret? (config vs credentials/auditing)

📝 **Teacher's Notes**
Show one diagram first, then the YAML. The leap from "a pod" to "a system" is the hard part.
Hook: "If this app earns $1M/hour, what breaks first?"

---
⬅️ **Prev:** [30.1 — AI Workloads](./../Phase-30-AI-Workloads/01-ai-workloads.md)
➡️ **Next:** [32.1 — Production Operations](./../Phase-32-Production-Operations/01-production-operations.md)
