# Module 12.1 — Secrets

🎯 **Learning Objective**
Store sensitive data (passwords, tokens, keys) in Kubernetes **Secrets** and mount or
inject them into Pods safely, and understand the main Secret types.

---

📖 **Theory**

A **Secret** is like a ConfigMap but intended for confidential data. Values are
base64-encoded at rest (not encrypted by default — use encryption-at-rest or an
external vault for real protection).

Common `type` values:
- `Opaque` — the default, arbitrary user-defined data.
- `kubernetes.io/tls` — a cert + private key pair (`tls.crt`, `tls.key`).
- `kubernetes.io/dockerconfigjson` — pull credentials for private image registries.

Create an Opaque secret imperatively:
```bash
kubectl create secret generic db-creds --from-literal=username=admin --from-literal=password=S3cr3t
```
or declaratively with `stringData` (plaintext; k8s base64-encodes on write):
```yaml
apiVersion: v1
kind: Secret
metadata: { name: db-creds }
type: Opaque
stringData:
  username: admin
  password: S3cr3t
```

Consume it like a ConfigMap: as env vars (`secretKeyRef`) or as a mounted volume.
**Rotation overview**: update the Secret, then roll the Deployment
(`kubectl rollout restart deploy/...`) so Pods pick up new values.

💡 **Analogy**
A Secret is a locked drawer in the office. The drawer is labeled, only holders of the
key (the Pod) can open it, and you swap the contents by re-keying the lock.

---

✍️ **Code Example** — Opaque Secret + Pod mounting it as a volume:
```yaml
apiVersion: v1
kind: Secret
metadata: { name: db-creds }
type: Opaque
stringData:
  username: admin
  password: S3cr3t
---
apiVersion: v1
kind: Pod
metadata: { name: db-client }
spec:
  containers:
    - name: db-client
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - name: creds
          mountPath: /etc/secrets
          readOnly: true
  volumes:
    - name: creds
      secret: { secretName: db-creds }
```

🧪 **Exercise**
1. Create the Secret and Pod above.
2. `kubectl exec db-client -- cat /etc/secrets/username` to read the value.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. Are Secrets encrypted at rest by default? (no — base64 only; enable encryption-at-rest)
2. What are three built-in Secret types? (`Opaque`, `kubernetes.io/tls`, `dockerconfigjson`)
3. How do you make a Pod see updated Secret data? (update Secret + rollout restart)
4. What field lets you write plaintext in YAML? (`stringData`)

📝 **Teacher's Notes**
Clear up the "base64 = encryption" myth immediately. For production, point to
Sealed Secrets / External Secrets / a vault. Show `kubectl get secret -o yaml` to
demonstrate the encoding.

---
⬅️ **Prev:** [11.1 — ConfigMaps](./../Phase-11-ConfigMaps/01-configmaps.md)
➡️ **Next:** [13.1 — Volumes](./../Phase-12-Secrets/01-secrets.md)
