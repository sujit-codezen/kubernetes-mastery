# Module 10.1 — Labels & Selectors

🎯 **Learning Objective**
Attach **labels** to Kubernetes objects and use **selectors** to group and target
them, so Services and Deployments can find exactly the Pods they manage.

---

📖 **Theory**

A **label** is a key/value pair attached to an object's `metadata.labels`. Labels
are for *organization*, not identification — many objects can share the same label.

A **selector** is a query over labels. Two flavors:
- `matchLabels` — a map of exact key=value matches (AND of all entries).
- `matchExpressions` — richer operators: `In`, `NotIn`, `Exists`, `DoesNotExist`.

Services use selectors to build their endpoint list, and Deployments use them to
own their Pods. If the selector and the Pod's labels don't line up, the Service
finds nothing and the Deployment creates orphan Pods.

Organization strategy: pick a small, stable set of labels like
`app`, `tier` (frontend/backend), `env` (dev/staging/prod), and `version`.

💡 **Analogy**
Labels are like colored sticky notes on file folders. A selector is "show me every
folder with a blue *and* a red note." The librarian (Service) instantly knows which
folders belong together.

---

✍️ **Code Example** — Deployment + Service using `matchLabels`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  selector:
    matchLabels: { app: web, tier: frontend }
  replicas: 3
  template:
    metadata:
      labels: { app: web, tier: frontend }
    spec:
      containers:
        - name: web
          image: nginx:1.27
          ports: [{ containerPort: 80 }]
---
apiVersion: v1
kind: Service
metadata: { name: web }
spec:
  selector: { app: web, tier: frontend }
  ports: [{ port: 80, targetPort: 80 }]
```

Query labeled objects:
```bash
kubectl get pods -l app=web,tier=frontend
kubectl get pods -l 'env in (dev,staging)'
```

🧪 **Exercise**
1. Apply the Deployment + Service above.
2. Run `kubectl get pods -l app=web` and confirm 3 Pods match.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. What is the difference between a label and a selector? (label = data; selector = query)
2. Why must a Deployment's `selector.matchLabels` match the Pod template labels? (to own the Pods)
3. What operator does `matchExpressions` add beyond exact match? (`In`, `NotIn`, `Exists`, `DoesNotExist`)
4. Does changing a selector on a live Service reroute traffic? (yes, endpoints update)

📝 **Teacher's Notes**
The #1 beginner bug: selector doesn't match template labels, so the Deployment
spins up Pods it can't see. Drill "selector == template labels" as a rule. Show
`kubectl get --show-labels` to make labels visible.

---
⬅️ **Prev:** [9.1 — Namespaces](./../Phase-09-Namespaces/01-namespaces.md)
➡️ **Next:** [11.1 — ConfigMaps](./../Phase-11-ConfigMaps/01-configmaps.md)
