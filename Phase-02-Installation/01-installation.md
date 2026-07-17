# Module 2.1 — Installation

🎯 **Learning Objective**
Compare the main ways to get a Kubernetes cluster (local vs managed cloud) and create
a local cluster with Kind so you have a sandbox to practice the whole course.

---

📖 **Theory**

**Local / lightweight** (great for learning & CI):
- **Minikube** — single-node cluster in a VM or container.
- **Kind** (Kubernetes IN Docker) — multi-node clusters as Docker containers.
- **k3d** — lightweight k3s (Rancher) wrapped in Docker.
- **k3s** — a tiny, production-grade K8s distribution for edge/IoT.

**Bare-metal / on-prem**:
- **kubeadm** — official tool to bootstrap a cluster from scratch on your own machines.

**Managed cloud** (you don't run the control plane):
- **AWS EKS**, **Azure AKS**, **Google GKE** — the big three managed Kubernetes services.

For this course you only need a local cluster. **Kind** is recommended: fast, free,
and supports multi-node topologies.

```bash
# Install Kind (macOS)
brew install kind

# Create a cluster from a config file
kind create cluster --config kind-cluster.yaml

# Talk to it
kubectl cluster-info
```

💡 **Analogy**
Local tools (Kind/Minikube) are like a folding camping stove — small, portable,
practice anywhere. Managed cloud (EKS/AKS/GKE) is a full restaurant kitchen you
rent; powerful but you pay and someone else maintains the appliances.

---

✍️ **Code Example** — a multi-node Kind config:
```yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
```

🧪 **Exercise**
1. Pick one local tool and install it.
2. Run `kind create cluster` (or `minikube start`) and confirm `kubectl get nodes`.
3. Run the practice file to write a Kind cluster manifest and print install commands.

---

✅ **Check Your Understanding**
1. What is the difference between a local cluster and a managed cloud cluster?
2. Which tool does this course recommend and why?
3. What problem does kubeadm solve that Minikube does not?
4. Name the three big managed Kubernetes services.

📝 **Teacher's Notes**
Don't let students get stuck installing. If Docker isn't available, suggest Minikube
with the Docker or virtualbox driver. Emphasize: the *cluster* is just the stage;
the lessons are about the objects you put on it. Hook: "Why would a company still
choose kubeadm over EKS?"

---
⬅️ **Prev:** [1.2 — Architecture Components](./../Phase-01-Orchestration-Fundamentals/02-architecture-components.md)
➡️ **Next:** [3.1 — kubectl](./../Phase-03-kubectl/01-kubectl.md)
