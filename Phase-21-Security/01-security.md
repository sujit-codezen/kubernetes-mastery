# Module 21.1 — Pod & Cluster Security

🎯 **Learning Objective**
Harden your workloads with Pod Security Standards, security contexts, network
policies, and safe secrets handling.

---

📖 **Theory**

**Pod Security Standards (PSS)** are three levels: `Privileged`, `Baseline`, and
`Restricted`. The `Restricted` profile is the most secure and disallows
privileged containers, host namespaces, and requires `runAsNonRoot`.

**Security context** sets per-pod/container security settings:
```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  capabilities:
    drop: ["ALL"]
```

**NetworkPolicies** control pod-to-pod traffic (default = allow all). They are
deny-by-default once any policy selects a pod.

**Image scanning** checks images for known CVEs before deploy. **Resource limits**
bound blast radius. **Secrets** should use Secret objects (or external secret
stores), not baked into images. **Admission controllers** (overview) intercept
requests to the API to validate or mutate them (e.g. Pod Security Admission).

💡 **Analogy**
A security context is the dress code + ID badge for a worker. A NetworkPolicy is
the building's visitor log — by default everyone's allowed until you post a guard.

---

✍️ **Code Example** — secure pod + NetworkPolicy:
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  labels: { app: secure-app }
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    capabilities:
      drop: ["ALL"]
  containers:
    - name: app
      image: nginx
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: default
spec:
  podSelector:
    matchLabels: { app: secure-app }
  policyTypes: ["Ingress", "Egress"]
```

🧪 **Exercise**
1. Run `practice/01-security-practice.sh` to generate and dry-run the manifests.
2. Review which capabilities were dropped and why.

---

✅ **Check Your Understanding**
1. What does `runAsNonRoot: true` enforce? (container can't run as UID 0)
2. What is the default network behavior before any NetworkPolicy? (allow all)
3. What do admission controllers do? (intercept/mutate API requests)

📝 **Teacher's Notes**
NetworkPolicy needs a CNI that supports it (many do). Emphasize `drop: ["ALL"]`
then add back only what's needed. Ask: "Where should secrets live?"

---
⬅️ **Prev:** [20.1 — RBAC](./../Phase-20-RBAC/01-rbac.md)
➡️ **Next:** [22.1 — Resource Management](./../Phase-22-Resource-Management/01-resource-management.md)
