# Module 26.1 — Operators & Custom Resources

🎯 **Learning Objective**
Extend Kubernetes with Custom Resource Definitions (CRDs) and Operators that
automate complex, stateful application lifecycle management via reconciliation.

---

📖 **Theory**

**CRDs (Custom Resource Definitions)** let you register new resource types with
the API server:
```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: databases.example.com
spec:
  group: example.com
  names:
    kind: Database
    plural: databases
  scope: Namespaced
  versions:
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              properties:
                replicas:
                  type: integer
```

**Operators** are custom controllers that watch your CRDs and **reconcile** the
cluster toward the desired state (like built-in controllers do for Deployments).

**Reconciliation loop**: observe current state → compare to desired → act to
close the gap. This is the core Kubernetes control-loop pattern.

💡 **Analogy**
A CRD is adding a new noun ("Database") to Kubernetes's vocabulary. An Operator is
a specialist hired to babysit that noun — backups, scaling, healing — forever.

---

✍️ **Code Example** — a CRD plus a custom resource instance:
```yaml
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: databases.example.com
spec:
  group: example.com
  names: { kind: Database, plural: databases, singular: database }
  scope: Namespaced
  versions:
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              properties:
                replicas: { type: integer }
---
apiVersion: example.com/v1
kind: Database
metadata:
  name: mydb
spec:
  replicas: 3
```

🧪 **Exercise**
1. Run `practice/01-operators-practice.sh` to generate and dry-run the CRD + instance.
2. Think about what an Operator controller would do for `spec.replicas: 3`.

---

✅ **Check Your Understanding**
1. What does a CRD register? (a new API resource type)
2. What is the reconciliation loop? (observe → compare → act)
3. How is an Operator different from a plain Deployment? (it encodes app-specific ops logic)

📝 **Teacher's Notes**
Operators are best explained after students know built-in controllers. Mention the
Operator SDK / Kubebuilder. Ask: "What app would benefit from an Operator vs a
plain manifest?"

---
⬅️ **Prev:** [25.1 — Helm](./../Phase-25-Helm/01-helm.md)
➡️ **Next:** [27.1 — CI/CD](./../Phase-27-CI-CD/01-cicd.md)
