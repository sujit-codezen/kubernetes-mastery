# Module 4.1 — YAML

🎯 **Learning Objective**
Read and write the Kubernetes YAML manifest structure (apiVersion/kind/metadata/spec)
and use lists, objects, and multi-document YAML confidently.

---

📖 **Theory**

Almost every K8s object is described in YAML with four top-level fields:

```yaml
apiVersion: v1          # which API group/version serves this resource
kind: Pod               # what type of object
metadata:               # name, labels, annotations, namespace
  name: web
  labels:
    app: web
spec:                   # the DESIRED state (what you want)
  containers:
    - name: web
      image: nginx
# status:                # (filled by the cluster, you never set this)
```

- **apiVersion** groups resources (e.g. `apps/v1`, `v1`, `networking.k8s.io/v1`).
- **kind** is the object type (Pod, Service, Deployment...).
- **metadata** holds identity (name, labels, annotations).
- **spec** is your desired state; **status** is reported back by controllers.

**YAML building blocks**:
- **Object / map**: `key: value` pairs, nested by indentation.
- **List / array**: items start with `- ` (dash + space).
- **Multi-document**: separate docs with `---` in one file.

💡 **Analogy**
A manifest is a shipping label + build order. `apiVersion/kind` says "what form this
is", `metadata` is the address tag, and `spec` is the instructions for what to build.
The warehouse (cluster) stamps a `status` receipt you can't fake.

---

✍️ **Code Example** — multi-document YAML (ConfigMap + Pod in one file):
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  GREETING: hello
---
apiVersion: v1
kind: Pod
metadata:
  name: web
spec:
  containers:
    - name: web
      image: nginx
```

🧪 **Exercise**
1. Write a Pod that mounts the ConfigMap above as an env var.
2. Validate your YAML indentation carefully (YAML is space-sensitive).
3. Run the practice file to generate a ConfigMap + Pod multi-doc and dry-run it.

---

✅ **Check Your Understanding**
1. Which four top-level fields appear on (almost) every K8s manifest?
2. Who sets the `status` field — you or the cluster?
3. How do you put two objects in a single YAML file?
4. Why must YAML indentation use spaces, not tabs?

📝 **Teacher's Notes**
YAML whitespace errors cause 80% of early frustration. Show a broken (tab) vs fixed
(space) example side by side. Mention anchors (`&`/`*`) only if asked — not core. Hook:
"Why is `apiVersion` not just always `v1`?" (resources live in different API groups.)

---
⬅️ **Prev:** [3.1 — kubectl](./../Phase-03-kubectl/01-kubectl.md)
➡️ **Next:** [5.1 — Pods](./../Phase-05-Pods/01-pods.md)
