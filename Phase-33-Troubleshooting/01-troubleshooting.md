# Module 33.1 — Troubleshooting Kubernetes

🎯 **Learning Objective**
Diagnose the most common Kubernetes failures — CrashLoopBackOff, ImagePullBackOff, Pending
pods, OOMKilled, DNS/ingress/storage/network issues — and know which `kubectl` command
reveals each.

---

📖 **Theory**

Most failures surface in `kubectl get pods` with a status. Read it like a symptom:

- **CrashLoopBackOff**: container starts then exits (app error, missing env, bad probe).
- **ImagePullBackOff**: image name/tag wrong or registry auth missing.
- **Pending**: scheduler can't place the pod (no nodes, taints, or insufficient resources).
- **OOMKilled**: container exceeded its memory limit; raise the limit or fix the leak.
- **DNS issues**: CoreDNS down or wrong `dnsConfig`; pods can't resolve service names.
- **Ingress errors**: bad path/host or missing backing Service.
- **Storage problems**: PVC stuck `Pending` (no StorageClass / provisioner).
- **NetworkPolicy**: pods blocked from talking to each other.

Always start with `kubectl describe pod` (events) and `kubectl logs`.

💡 **Analogy**
A pod is a patient; the status is the symptom, `describe` is the chart, `logs` is the
patient's own story. You diagnose before you prescribe.

---

✍️ **Code Example**

Inspect a failing pod:

```bash
kubectl get pods
kubectl describe pod broken-pod     # shows events (why it failed)
kubectl logs broken-pod --previous  # last crashed container's logs
```

Common fix — give a memory limit so OOMKilled stops:

```yaml
resources:
  limits:
    memory: "512Mi"
```

🧪 **Exercise**
1. Run the practice file to generate a "broken-on-purpose" pod + a diagnostic cheat-sheet.
2. Dry-run validate the manifest.
3. For each status above, write which `kubectl` command you'd run first.

---

✅ **Check Your Understanding**
1. What's the first command for any broken pod? (`kubectl describe pod` + `logs`)
2. What causes Pending? (no schedulable node / resources / taints)
3. What causes OOMKilled? (memory usage exceeded the limit)

📝 **Teacher's Notes**
Teach the "3-step reflex": get → describe → logs. Most panic stops there. Hook: "The error
message already told you the answer — you just have to read it."

---
⬅️ **Prev:** [32.1 — Production Operations](./../Phase-32-Production-Operations/01-production-operations.md)
➡️ **Next:** — (end of roadmap)
