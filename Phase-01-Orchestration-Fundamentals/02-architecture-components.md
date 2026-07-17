# Module 1.2 — Architecture Components

🎯 **Learning Objective**
Identify the major control-plane and node components of Kubernetes and explain what
each one does (API Server, etcd, Scheduler, controllers, kubelet, kube-proxy, and
the runtimes/plugins).

---

📖 **Theory**

**Control plane components** (the brain):
- **API Server** — the front door. All commands and communication go through it.
- **etcd** — the cluster's consistent, distributed key-value **memory** (storage).
- **Scheduler** — watches for unscheduled pods and picks a node for them.
- **Controller Manager** — runs controllers that drive the cluster toward desired
  state (e.g. replication, node, endpoints controllers).
- **Cloud Controller Manager** — talks to the cloud provider (load balancers, etc.).

**Node components** (on every worker):
- **kubelet** — the node agent; ensures containers described in pods are running.
- **kube-proxy** — maintains network rules so pods can talk/reach Services.
- **Container Runtime** — actually runs containers (containerd, CRI-O).

**Plugin interfaces** (so K8s stays pluggable):
- **CRI** (Container Runtime Interface) — swap the runtime.
- **CNI** (Container Network Interface) — pod networking (Calico, Cilium).
- **CSI** (Container Storage Interface) — volumes/storage.

💡 **Analogy**
The control plane is the airport tower (API Server = radio, etcd = logbook,
Scheduler = gate assignment, Controller Manager = operations staff). Kubelets are
the ground crews at each gate, kube-proxy is the taxiway signage, and CNI/CSI are
the fuel and baggage systems you can swap per airline.

---

✍️ **Code Example** — a static pod (managed directly by kubelet, not the scheduler):
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: static-web
  namespace: kube-system
spec:
  containers:
    - name: web
      image: nginx
      ports:
        - containerPort: 80
```

🧪 **Exercise**
1. List the five control-plane components and one sentence each on their job.
2. Explain CRI vs CNI vs CSI in your own words.
3. Run the practice file to render an architecture diagram (as comments) and
   dry-run a static-pod manifest.

---

✅ **Check Your Understanding**
1. Why is etcd described as the cluster's "memory"?
2. What does the Scheduler decide, and what does it NOT do?
3. What is the difference between the Controller Manager and the Cloud Controller Manager?
4. What are CRI, CNI, and CSI, and why are they interfaces?

📝 **Teacher's Notes**
Keep a single diagram visible the whole phase. Students often think kubelet = scheduler;
clarify kubelet *runs* what the control plane *decides*. A hook question: "If the API
Server goes down, can existing pods keep serving traffic?" (Yes — kubelet already has
its pods; but nothing new can be scheduled.)

---
⬅️ **Prev:** [1.1 — Orchestration Fundamentals](./01-orchestration-fundamentals.md)
➡️ **Next:** [2.1 — Installation](./../Phase-02-Installation/01-installation.md)
