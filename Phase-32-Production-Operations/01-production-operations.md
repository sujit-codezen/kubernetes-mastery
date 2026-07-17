# Module 32.1 — Production Operations

🎯 **Learning Objective**
Operate Kubernetes in production: upgrade clusters, back up etcd, plan DR, run rolling
updates/rollbacks, and understand blue/green, canary, and troubleshooting.

---

📖 **Theory**

**Cluster upgrades** move control-plane + node versions gradually; drain nodes so pods
reschedule safely. **etcd backup** is your cluster's source of truth — snapshot it
(`etcdctl snapshot save`) regularly; **DR** restores from that snapshot.

**Rolling updates** replace pods gradually (covered in Phase 27). For safer releases:
- **Blue/Green**: run two full environments, switch traffic at the Ingress.
- **Canary**: send a small % of traffic to the new version via weighted routing/labels.

Troubleshooting uses `kubectl get`, `describe`, `logs`, and `events` to find root cause.

💡 **Analogy**
Upgrades are repainting the plane mid-flight; etcd backup is the black box; blue/green is
opening a second restaurant and flipping the sign; canary is seating a few guests at the new
menu before inviting everyone.

---

✍️ **Code Example**

Backing up etcd (control-plane node):

```bash
ETCDCTL_API=3 etcdctl snapshot save /backup/etcd.db \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key
```

A canary uses a Service selecting both stable + canary pods:

```yaml
spec:
  selector:
    app: myapp   # matches both stable and canary via shared label
```

🧪 **Exercise**
1. Run the practice file to generate a canary rollout (two Deployments + a shared Service).
2. Dry-run validate all manifests.
3. Flip the Service selector to point only at the canary to "promote" it.

---

✅ **Check Your Understanding**
1. What does an etcd snapshot protect? (the entire cluster state)
2. Blue/green vs canary — what's the difference? (full swap vs gradual % shift)
3. First command when a pod is broken? (`kubectl describe pod` / `kubectl logs`)

📝 **Teacher's Notes**
Etcd is the scariest topic for beginners — make it concrete with the black-box metaphor.
Hook: "If the whole cluster died tonight, could you rebuild it by breakfast?"

---
⬅️ **Prev:** [31.1 — Enterprise Architecture](./../Phase-31-Enterprise-Architecture/01-enterprise-architecture.md)
➡️ **Next:** [33.1 — Troubleshooting](./../Phase-33-Troubleshooting/01-troubleshooting.md)
