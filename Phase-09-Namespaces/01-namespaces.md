# Module 9.1 — Namespaces

🎯 **Learning Objective**
Understand what Kubernetes namespaces are, explore the built-in ones, and create a
custom namespace to isolate your own workloads from the rest of the cluster.

---

📖 **Theory**

A **Namespace** is a way to divide a single physical cluster into multiple virtual
clusters. Most objects (Pods, Deployments, Services, ConfigMaps) live *inside* a
namespace; a few cluster-wide objects (Nodes, PersistentVolumes) do not.

Kubernetes ships with three well-known namespaces:
- `default` — where your objects go if you don't specify one.
- `kube-system` — system components (the API server, scheduler, DNS, CNI). Never
  put your app here.
- `kube-public` — readable by everyone (even unauthenticated), used for
  cluster-info bootstrap. Usually leave it alone.

Namespaces give you **resource isolation**: you can set quotas, RBAC, and network
policies per namespace, and names only need to be unique *within* a namespace.

Create one with `kubectl create namespace NAME`, or declaratively with a manifest:
```bash
kubectl create namespace dev-team
```

Scope objects to a namespace by setting `metadata.namespace`, or by passing
`-n dev-team` on the command line.

💡 **Analogy**
A namespace is like an apartment building floor. Everyone shares the same building
(cluster), but each floor has its own mailboxes, locks, and rules. You can't just
walk into another floor's apartment.

---

✍️ **Code Example** — a pod scoped to a custom namespace:
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: dev-team
---
apiVersion: v1
kind: Pod
metadata:
  name: hello
  namespace: dev-team
  labels:
    app: hello
spec:
  containers:
    - name: hello
      image: nginx:1.27
      ports:
        - containerPort: 80
```

Run it with `kubectl apply -f ns.yaml -n dev-team` (or `-n dev-team` is implied by
the manifest). List namespaced objects with `kubectl get pods -n dev-team`.

🧪 **Exercise**
1. Create the `dev-team` namespace and the pod above.
2. Run `kubectl get pods --all-namespaces` and confirm the pod appears under
   `dev-team`, not `default`.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. Which three namespaces are created by default? (`default`, `kube-system`, `kube-public`)
2. Do Nodes live inside a namespace? (No — they are cluster-scoped.)
3. How do you make a Pod appear in `dev-team`? (`metadata.namespace: dev-team` or `-n`)
4. What does a namespace NOT protect you from by itself? (network traffic — needs NetworkPolicy)

📝 **Teacher's Notes**
Beginners confuse namespaces with network isolation — they are *not* the same.
Namespaces are a naming/organization boundary; use NetworkPolicy for traffic
isolation. Mention ResourceQuota as the "why" for real teams.

---
⬅️ **Prev:** [8.1 — Services](./../Phase-08-Services/01-services.md)
➡️ **Next:** [10.1 — Labels & Selectors](./../Phase-10-Labels-Selectors/01-labels-selectors.md)
