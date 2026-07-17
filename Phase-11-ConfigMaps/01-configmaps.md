# Module 11.1 — ConfigMaps

🎯 **Learning Objective**
Use **ConfigMaps** to keep configuration separate from container images, and consume
that config inside Pods as environment variables or mounted files.

---

📖 **Theory**

A **ConfigMap** stores non-secret configuration data as key/value pairs. It decouples
your code from its environment so the same image runs in dev, staging, and prod just
by swapping the ConfigMap.

You can create one imperatively:
```bash
kubectl create configmap app-config --from-literal=LOG_LEVEL=info --from-literal=PORT=8080
```
or declaratively in YAML with a `data:` block.

Consume it in two main ways:
- **As env vars** — `envFrom` or individual `valueFrom.configMapKeyRef`.
- **As a mounted file** — a `volume` of type `configMap` appears as files whose
  names are the keys and contents are the values.

Updates: changing a ConfigMap eventually updates mounted files (via kubelet sync),
but env vars are NOT updated automatically — you must restart the Pod.

💡 **Analogy**
A ConfigMap is the restaurant's chalkboard menu. The kitchen (container) is the same;
only the specials (config) change. You don't rebuild the kitchen to change the price.

---

✍️ **Code Example** — ConfigMap + Pod consuming it both ways:
```yaml
apiVersion: v1
kind: ConfigMap
metadata: { name: app-config }
data:
  LOG_LEVEL: info
  PORT: "8080"
---
apiVersion: v1
kind: Pod
metadata: { name: app }
spec:
  containers:
    - name: app
      image: myapp:1.0
      env:
        - name: LOG_LEVEL
          valueFrom: { configMapKeyRef: { name: app-config, key: LOG_LEVEL } }
      volumeMounts:
        - name: cfg
          mountPath: /etc/config
  volumes:
    - name: cfg
      configMap: { name: app-config }
```

🧪 **Exercise**
1. Create the ConfigMap and Pod above.
2. `kubectl exec app -- env | grep LOG_LEVEL` to confirm the env var.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. What kind of data should NOT go in a ConfigMap? (secrets — use a Secret)
2. How do you mount a ConfigMap as files? (a `configMap` volume)
3. Do env-var-based configs auto-update when the ConfigMap changes? (no — restart needed)
4. What flag creates a ConfigMap from literal values? (`--from-literal`)

📝 **Teacher's Notes**
Stress the secret-vs-config boundary early. Show that mounted files update but env
doesn't — this surprises everyone. Mention `immutable: true` ConfigMaps for safety
at scale.

---
⬅️ **Prev:** [10.1 — Labels & Selectors](./../Phase-10-Labels-Selectors/01-labels-selectors.md)
➡️ **Next:** [12.1 — Secrets](./../Phase-11-ConfigMaps/01-configmaps.md)
