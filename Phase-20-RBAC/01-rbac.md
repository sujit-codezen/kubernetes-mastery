# Module 20.1 — RBAC (Role-Based Access Control)

🎯 **Learning Objective**
Control who and what can access the Kubernetes API using ServiceAccounts, Roles,
ClusterRoles, and their bindings — following least privilege.

---

📖 **Theory**

**Users** are managed outside Kubernetes (by your cloud provider or certs). Inside
the cluster, **ServiceAccounts** identify *workloads* (pods), not people.

**Roles** grant permissions *within* a namespace; **ClusterRoles** grant
cluster-wide permissions (or reusable permission sets). Permissions list
`apiGroups`, `resources`, and `verbs`:
```yaml
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
```

**RoleBinding** ties a Role (or ClusterRole) to subjects (users, groups, or
ServiceAccounts) in a namespace. **ClusterRoleBinding** ties a ClusterRole
cluster-wide.

**Least privilege**: grant only the verbs/resources a workload actually needs.

💡 **Analogy**
A Role is a keycard that opens one floor's doors. A ClusterRole opens every
floor. A RoleBinding hands the card to a specific person on that floor.

---

✍️ **Code Example** — ServiceAccount + Role + RoleBinding (read pods):
```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: reader
  namespace: default
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: default
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-pods
  namespace: default
subjects:
  - kind: ServiceAccount
    name: reader
    namespace: default
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
```

🧪 **Exercise**
1. Run `practice/01-rbac-practice.sh` to generate and dry-run the manifests.
2. Test the SA token with `kubectl auth can-i list pods --as=system:serviceaccount:default:reader`.

---

✅ **Check Your Understanding**
1. What identifies a workload internally in K8s? (a ServiceAccount)
2. Role vs RoleBinding — what's the difference? (Role = permissions; RoleBinding = assignment)
3. What principle should you follow? (least privilege)

📝 **Teacher's Notes**
Students mix up Role/RoleBinding and ClusterRole/ClusterRoleBinding. Clarify that
a RoleBinding can reference a ClusterRole (for non-namespaced reuse). Ask: "Why
not just give everything cluster-admin?"

---
⬅️ **Prev:** [19.1 — Jobs](./../Phase-19-Jobs/01-jobs.md)
➡️ **Next:** [21.1 — Security](./../Phase-21-Security/01-security.md)
