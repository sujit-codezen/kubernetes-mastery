# Module 1.1 — Orchestration Fundamentals

🎯 **Learning Objective**
Understand what Kubernetes is, why container orchestration matters, and the core
architecture of a cluster (control plane vs worker nodes, desired state, and the
reconciliation loop).

---

📖 **Theory**

**Containers** package an app with its dependencies so it runs the same anywhere.
But running one container is easy — running hundreds across many machines, healing
failures, scaling, and updating them without downtime is the hard part. That is
**container orchestration**, and **Kubernetes (K8s)** is the dominant tool for it.

Kubernetes solves problems like:
- **Scheduling**: placing containers on the right node automatically.
- **Self-healing**: restarting or rescheduling crashed containers.
- **Scaling**: adding/removing replicas based on demand.
- **Updates**: rolling out new versions with zero downtime and easy rollback.

A **cluster** has two kinds of machines:
- **Control plane** — the brain. It decides what should run and where.
- **Worker nodes** — the muscle. They actually run your containers.

Kubernetes is **declarative**: you describe the **desired state** (e.g. "run 3
nginx pods") in a manifest. A **reconciliation loop** continuously observes the
actual state and makes changes until actual == desired.

```text
desired state ──▶ API Server ──▶ controllers observe ──▶ act ──▶ actual state
     ▲                                                              │
     └──────────────────── reconcile until match ───────────────────┘
```

💡 **Analogy**
Kubernetes is a hotel manager. You say "I want 3 clean rooms with double beds"
(desired state). The manager checks constantly and if a room gets dirty or a guest
leaves, they clean/refill until exactly 3 match your request — without you lifting
a finger.

---

✍️ **Code Example** — talking to the cluster:
```bash
# kubectl is the CLI that sends your desired state to the API Server
kubectl apply -f pod.yaml        # declare desired state
kubectl get pods                 # observe actual state
kubectl explain pod              # read the schema (no cluster needed)
```

🧪 **Exercise**
1. Run `kubectl explain pod --recursive` and skim the fields.
2. Draw your own desired-state vs actual-state loop on paper.
3. Run the practice file to generate a cheat note + a tiny pod dry-run.

---

✅ **Check Your Understanding**
1. What problem does container orchestration solve that a single `docker run` does not?
2. What is the difference between the control plane and a worker node?
3. What is "desired state" and how does the reconciliation loop use it?
4. Is Kubernetes imperative or declarative? Why does that matter?

📝 **Teacher's Notes**
Beginners confuse "orchestration" with "running containers." Stress that K8s is
about *managing many containers over time*, not launching one. The reconciliation
loop is the single most important idea — repeat it. Ask: "What happens if a node
dies at 3am?" to make self-healing concrete.

---
⬅️ **Prev:** [Start of course](#)
➡️ **Next:** [1.2 — Architecture Components](./02-architecture-components.md)
