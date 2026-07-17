# Module 14.1 — Persistent Storage

🎯 **Learning Objective**
Request durable, cluster-level storage with **PersistentVolumes**, **PersistentVolumeClaims**,
and **StorageClasses**, and understand access modes and reclaim policies.

---

📖 **Theory**

Pods shouldn't care *where* storage physically lives. Kubernetes splits this into:
- **PersistentVolume (PV)** — a piece of storage in the cluster (provisioned by an
  admin, or dynamically). It's a cluster-scoped resource.
- **PersistentVolumeClaim (PVC)** — a *request* for storage by a user. It's
  namespaced. The scheduler binds a PVC to a matching PV.
- **StorageClass** — describes the "class" of storage (fast SSD, slow HDD) and
  enables **dynamic provisioning**: when a PVC asks for a class, a PV is created
  automatically.

**Access modes** describe how the volume can be mounted:
- `ReadWriteOnce` (RWO) — one node, read-write.
- `ReadOnlyMany` (ROX) — many nodes, read-only.
- `ReadWriteMany` (RWX) — many nodes, read-write.

**Reclaim policies** say what happens to the PV when the PVC is deleted:
- `Retain` — keep the data (admin must clean up).
- `Delete` — remove the PV and backing storage.
- `Recycle` — deprecated basic scrub.

💡 **Analogy**
A PV is an apartment; a PVC is your lease application; a StorageClass is the building
type (luxury vs. budget). The landlord (provisioner) assigns you an apartment that
matches your application.

---

✍️ **Code Example** — StorageClass + PVC + Pod using the PVC:
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata: { name: fast-ssd }
provisioner: kubernetes.io/no-provisioner
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data-pvc }
spec:
  storageClassName: fast-ssd
  accessModes: [ReadWriteOnce]
  resources: { requests: { storage: 1Gi } }
---
apiVersion: v1
kind: Pod
metadata: { name: storage-demo }
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - { name: data, mountPath: /data }
  volumes:
    - name: data
      persistentVolumeClaim: { claimName: data-pvc }
```

🧪 **Exercise**
1. Apply the StorageClass, PVC, and Pod above.
2. `kubectl get pvc` and watch the PVC reach `Bound`.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. What binds a PVC to storage? (a PV, statically or dynamically provisioned)
2. What enables dynamic provisioning? (a StorageClass with a provisioner)
3. Which access mode allows many nodes to write? (ReadWriteMany)
4. What does `reclaimPolicy: Delete` do on PVC deletion? (deletes the PV + backing store)

📝 **Teacher's Notes**
The mental model "PVC is to storage what a Pod is to a Node" lands well. Emphasize
that without a StorageClass, someone must pre-create the PV. Note `WaitForFirstConsumer`
delays binding until a Pod uses the PVC.

---
⬅️ **Prev:** [13.1 — Volumes](./../Phase-13-Volumes/01-volumes.md)
➡️ **Next:** [15.1 — Ingress](./../Phase-14-Persistent-Storage/01-persistent-storage.md)
