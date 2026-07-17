# Module 13.1 — Volumes

🎯 **Learning Objective**
Understand Kubernetes **Volumes** and use them to give Pods scratch space and to
inject ConfigMaps and Secrets as files that survive container restarts.

---

📖 **Theory**

A container's filesystem is **ephemeral** — it dies with the container. A **Volume**
is storage attached to a Pod that lives for the Pod's lifetime (not the container's),
so data survives container crashes and restarts.

Common volume types:
- `emptyDir` — a fresh empty directory created when the Pod starts; wiped on Pod deletion.
  Great for scratch space or sharing files between containers in the same Pod.
- `hostPath` — mounts a file/dir from the node's filesystem. Useful for node tools,
  but ties you to a specific node (use with care).
- `configMap` / `secret` — project ConfigMap/Secret data as files (see Phases 11–12).
- `persistentVolumeClaim` — request durable storage (Phase 14).
- `csi` — Container Storage Interface drivers for third-party storage backends.

Volumes are declared at the Pod level (`spec.volumes`) and exposed to containers via
`volumeMounts` with a `mountPath`.

💡 **Analogy**
A volume is a shared external hard drive plugged into the Pod's USB port. Unplug the
container (restart), the drive stays; delete the whole Pod (unplug the machine), the
drive goes away (unless it's a persistent one).

---

✍️ **Code Example** — Pod using `emptyDir`, a ConfigMap volume, and a Secret volume:
```yaml
apiVersion: v1
kind: Pod
metadata: { name: vol-demo }
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - { name: scratch, mountPath: /scratch }
        - { name: cfg, mountPath: /etc/config }
        - { name: creds, mountPath: /etc/secrets, readOnly: true }
  volumes:
    - name: scratch
      emptyDir: {}
    - name: cfg
      configMap: { name: app-config }
    - name: creds
      secret: { secretName: db-creds }
```

🧪 **Exercise**
1. Create the Pod above (assuming `app-config` and `db-creds` exist from earlier phases).
2. `kubectl exec vol-demo -- ls /scratch /etc/config /etc/secrets`.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. Does an `emptyDir` survive a container restart? (yes) a Pod deletion? (no)
2. What problem do volumes solve for containers? (ephemeral filesystem)
3. Which volume type injects a ConfigMap as files? (`configMap`)
4. Why is `hostPath` risky? (node coupling, security, not portable)

📝 **Teacher's Notes**
The key insight: volume lifetime = Pod lifetime, not container. The multi-container
shared-`emptyDir` pattern (sidecar) is a great concrete example. Distinguish
`emptyDir` (scratch) from PVCs (durable) before Phase 14.

---
⬅️ **Prev:** [12.1 — Secrets](./../Phase-12-Secrets/01-secrets.md)
➡️ **Next:** [14.1 — Persistent Storage](./../Phase-13-Volumes/01-volumes.md)
