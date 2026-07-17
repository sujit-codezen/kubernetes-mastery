# ☸️ Kubernetes Mastery Roadmap (2026)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Phases](https://img.shields.io/badge/phases-33-326ce5.svg)](#the-roadmap)
[![Built with](https://img.shields.io/badge/built%20with-Kubernetes-326CE5.svg)](https://kubernetes.io/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](#contributing)

> **Written by a student, for students.** Every lesson is structured so you can *learn it*
> and then *teach it to someone else*.

Become capable of designing, deploying, scaling, securing, and operating **production
Kubernetes clusters** for modern applications — Django, FastAPI, Flask, React, Next.js,
PostgreSQL, Redis, Celery, microservices, and AI workloads.

> 📌 **Prerequisites:** Comfort with Linux and Docker helps a lot. Pairs well with
> [Docker](../docker-course/README.md), [Linux](../linux-course/README.md),
> [Django](../django-course/README.md), [FastAPI](../fastapi-course/README.md),
> [PostgreSQL](../postgres-course/README.md), and [Redis](../redis-course/README.md).

## 🧭 How to use this repo (two hats)

- **🎓 Student hat** — read 📖 Theory, run the `practice/*.sh` (it generates real YAML and
  dry-runs it with `kubectl`), answer ✅ Check-your-understanding.
- **👨‍🏫 Teacher hat** — use 📝 Teacher's Notes to explain the topic simply and add examples.

Every lesson follows the same layout (see [STYLE.md](./STYLE.md)):

```
🎯 Learning Objective
📖 Theory
💡 Analogy
✍️ Code Example
🧪 Exercise
✅ Check Your Understanding
📝 Teacher's Notes
```

Each module ships a `practice/NN-*.sh` file — every line commented, split into a worked
Part 1 and a **YOUR TURN** Part 2. It writes Kubernetes YAML to a temp dir and validates it
with `kubectl --dry-run=client` (no cluster needed) when `kubectl` is available; otherwise it
prints the manifest with a friendly note. Always exits 0.

## ⚙️ Setup

```bash
# Install a local cluster:
brew install kubectl            # the CLI
brew install kind               # Kubernetes IN Docker (local clusters)
kind create cluster --name dev  # or: minikube start / k3d cluster create dev

# Verify:
kubectl version --client
kubectl get nodes
```

## 🗺️ The Roadmap

| # | Phase | Status |
|---|-------|--------|
| 1 | [Container Orchestration Fundamentals](./Phase-01-Orchestration-Fundamentals/) | ✅ done |
| 2 | [Installation](./Phase-02-Installation/) | ✅ done |
| 3 | [kubectl](./Phase-03-kubectl/) | ✅ done |
| 4 | [YAML](./Phase-04-YAML/) | ✅ done |
| 5 | [Pods](./Phase-05-Pods/) | ✅ done |
| 6 | [ReplicaSets](./Phase-06-ReplicaSets/) | ✅ done |
| 7 | [Deployments](./Phase-07-Deployments/) | ✅ done |
| 8 | [Services](./Phase-08-Services/) | ✅ done |
| 9 | [Namespaces](./Phase-09-Namespaces/) | ✅ done |
| 10 | [Labels & Selectors](./Phase-10-Labels-Selectors/) | ✅ done |
| 11 | [ConfigMaps](./Phase-11-ConfigMaps/) | ✅ done |
| 12 | [Secrets](./Phase-12-Secrets/) | ✅ done |
| 13 | [Volumes](./Phase-13-Volumes/) | ✅ done |
| 14 | [Persistent Storage](./Phase-14-Persistent-Storage/) | ✅ done |
| 15 | [Ingress](./Phase-15-Ingress/) | ✅ done |
| 16 | [Networking](./Phase-16-Networking/) | ✅ done |
| 17 | [Health Checks](./Phase-17-Health-Checks/) | ✅ done |
| 18 | [Scaling](./Phase-18-Scaling/) | ✅ done |
| 19 | [Jobs](./Phase-19-Jobs/) | ✅ done |
| 20 | [RBAC](./Phase-20-RBAC/) | ✅ done |
| 21 | [Security](./Phase-21-Security/) | ✅ done |
| 22 | [Resource Management](./Phase-22-Resource-Management/) | ✅ done |
| 23 | [Monitoring](./Phase-23-Monitoring/) | ✅ done |
| 24 | [Logging](./Phase-24-Logging/) | ✅ done |
| 25 | [Helm](./Phase-25-Helm/) | ✅ done |
| 26 | [Operators (Concepts)](./Phase-26-Operators/) | ✅ done |
| 27 | [CI/CD Integration](./Phase-27-CI-CD/) | ✅ done |
| 28 | [Kubernetes for Python](./Phase-28-Kubernetes-for-Python/) | ✅ done |
| 29 | [Kubernetes for Frontend](./Phase-29-Kubernetes-for-Frontend/) | ✅ done |
| 30 | [AI Workloads](./Phase-30-AI-Workloads/) | ✅ done |
| 31 | [Enterprise Architecture](./Phase-31-Enterprise-Architecture/) | ✅ done |
| 32 | [Production Operations](./Phase-32-Production-Operations/) | ✅ done |
| 33 | [Troubleshooting](./Phase-33-Troubleshooting/) | ✅ done |

<details>
<summary><b>Phase 1 — Container Orchestration Fundamentals</b> ✅</summary>

- [M1: What is Kubernetes, container orchestration, why K8s, problems it solves, cluster architecture, control plane, worker nodes, desired state, declarative config, reconciliation loop](./Phase-01-Orchestration-Fundamentals/01-orchestration-fundamentals.md)
- [M2: Core components — API Server, etcd, Scheduler, Controller Manager, Cloud Controller Manager, kubelet, kube-proxy, Container Runtime, CNI, CSI, CRI](./Phase-01-Orchestration-Fundamentals/02-architecture-components.md)

</details>

<details>
<summary><b>Phase 2 — Installation</b> ✅</summary>

- [M1: Local & managed clusters — Minikube, Kind, k3d, k3s, kubeadm overview, AWS EKS, Azure AKS, Google GKE](./Phase-02-Installation/01-installation.md)

</details>

<details>
<summary><b>Phase 3 — kubectl</b> ✅</summary>

- [M1: Core commands — get/describe/logs/exec/apply/delete/edit/scale/rollout/top/cp/port-forward/config/version/api-resources/explain; flags, namespaces, selectors, labels, contexts](./Phase-03-kubectl/01-kubectl.md)

</details>

<details>
<summary><b>Phase 4 — YAML</b> ✅</summary>

- [M1: apiVersion/kind/metadata/spec/status; YAML syntax — lists, objects, anchors, multi-document YAML](./Phase-04-YAML/01-yaml.md)

</details>

<details>
<summary><b>Phase 5 — Pods</b> ✅</summary>

- [M1: Pod lifecycle, multi-container pods, init containers, sidecar pattern, ephemeral containers, restart policies](./Phase-05-Pods/01-pods.md)

</details>

<details>
<summary><b>Phase 6 — ReplicaSets</b> ✅</summary>

- [M1: Replica management, self-healing, scaling](./Phase-06-ReplicaSets/01-replicasets.md)

</details>

<details>
<summary><b>Phase 7 — Deployments</b> ✅</summary>

- [M1: Rolling update, recreate strategy, rollback, revision history, pause/resume](./Phase-07-Deployments/01-deployments.md)

</details>

<details>
<summary><b>Phase 8 — Services</b> ✅</summary>

- [M1: ClusterIP, NodePort, LoadBalancer, ExternalName; service discovery, DNS, endpoints, selectors](./Phase-08-Services/01-services.md)

</details>

<details>
<summary><b>Phase 9 — Namespaces</b> ✅</summary>

- [M1: Default, kube-system, kube-public, custom namespaces, resource isolation](./Phase-09-Namespaces/01-namespaces.md)

</details>

<details>
<summary><b>Phase 10 — Labels & Selectors</b> ✅</summary>

- [M1: Labels, selectors, matchLabels, matchExpressions, organization strategy](./Phase-10-Labels-Selectors/01-labels-selectors.md)

</details>

<details>
<summary><b>Phase 11 — ConfigMaps</b> ✅</summary>

- [M1: Environment variables, mounted files, configuration separation, updates](./Phase-11-ConfigMaps/01-configmaps.md)

</details>

<details>
<summary><b>Phase 12 — Secrets</b> ✅</summary>

- [M1: Opaque, TLS, Docker registry secrets, secret mounting, rotation overview](./Phase-12-Secrets/01-secrets.md)

</details>

<details>
<summary><b>Phase 13 — Volumes</b> ✅</summary>

- [M1: emptyDir, hostPath, PersistentVolumeClaim, ConfigMap, Secret, CSI volumes](./Phase-13-Volumes/01-volumes.md)

</details>

<details>
<summary><b>Phase 14 — Persistent Storage</b> ✅</summary>

- [M1: PersistentVolume, PersistentVolumeClaim, StorageClass, dynamic provisioning, access modes, reclaim policies](./Phase-14-Persistent-Storage/01-persistent-storage.md)

</details>

<details>
<summary><b>Phase 15 — Ingress</b> ✅</summary>

- [M1: Ingress resources, ingress controller, Nginx ingress, routing, TLS, path rules, host rules](./Phase-15-Ingress/01-ingress.md)

</details>

<details>
<summary><b>Phase 16 — Networking</b> ✅</summary>

- [M1: Pod networking, cluster networking, CNI plugins, DNS, services, network policies](./Phase-16-Networking/01-networking.md)

</details>

<details>
<summary><b>Phase 17 — Health Checks</b> ✅</summary>

- [M1: Liveness, readiness, startup probes; health endpoints](./Phase-17-Health-Checks/01-health-checks.md)

</details>

<details>
<summary><b>Phase 18 — Scaling</b> ✅</summary>

- [M1: Manual scaling, Horizontal Pod Autoscaler, Vertical Pod Autoscaler (concepts), Cluster Autoscaler (concepts)](./Phase-18-Scaling/01-scaling.md)

</details>

<details>
<summary><b>Phase 19 — Jobs</b> ✅</summary>

- [M1: Jobs, CronJobs, batch processing, scheduled tasks](./Phase-19-Jobs/01-jobs.md)

</details>

<details>
<summary><b>Phase 20 — RBAC</b> ✅</summary>

- [M1: Users (concepts), ServiceAccounts, Roles, ClusterRoles, RoleBindings, ClusterRoleBindings, least privilege](./Phase-20-RBAC/01-rbac.md)

</details>

<details>
<summary><b>Phase 21 — Security</b> ✅</summary>

- [M1: Pod Security Standards, security context, network policies, image scanning, resource limits, secrets management, admission controllers (overview)](./Phase-21-Security/01-security.md)

</details>

<details>
<summary><b>Phase 22 — Resource Management</b> ✅</summary>

- [M1: CPU/memory requests & limits, QoS classes, ResourceQuotas, LimitRanges](./Phase-22-Resource-Management/01-resource-management.md)

</details>

<details>
<summary><b>Phase 23 — Monitoring</b> ✅</summary>

- [M1: Metrics Server, Prometheus (overview), Grafana (overview), logs, events, health monitoring](./Phase-23-Monitoring/01-monitoring.md)

</details>

<details>
<summary><b>Phase 24 — Logging</b> ✅</summary>

- [M1: kubectl logs, centralized logging concepts, log aggregation, sidecar logging pattern](./Phase-24-Logging/01-logging.md)

</details>

<details>
<summary><b>Phase 25 — Helm</b> ✅</summary>

- [M1: Charts, values, templates, releases, dependencies, upgrades, rollbacks](./Phase-25-Helm/01-helm.md)

</details>

<details>
<summary><b>Phase 26 — Operators (Concepts)</b> ✅</summary>

- [M1: CRDs, Operators, reconciliation, custom controllers](./Phase-26-Operators/01-operators.md)

</details>

<details>
<summary><b>Phase 27 — CI/CD Integration</b> ✅</summary>

- [M1: GitHub Actions, build images, push images, deploy to K8s, rolling deployments, rollbacks](./Phase-27-CI-CD/01-cicd.md)

</details>

<details>
<summary><b>Phase 28 — Kubernetes for Python</b> ✅</summary>

- [M1: Deploy Django (Gunicorn, static/media, Celery, Redis, PostgreSQL), FastAPI (Uvicorn, async workers), Flask (Gunicorn); health checks; scaling](./Phase-28-Kubernetes-for-Python/01-kubernetes-python.md)

</details>

<details>
<summary><b>Phase 29 — Kubernetes for Frontend</b> ✅</summary>

- [M1: Deploy React, Next.js, static sites, SSR applications](./Phase-29-Kubernetes-for-Frontend/01-kubernetes-frontend.md)

</details>

<details>
<summary><b>Phase 30 — AI Workloads</b> ✅</summary>

- [M1: Deploy FastAPI AI API, Ollama, vector database, Redis, PostgreSQL; GPU workloads (concepts); batch inference jobs](./Phase-30-AI-Workloads/01-ai-workloads.md)

</details>

<details>
<summary><b>Phase 31 — Enterprise Architecture</b> ✅</summary>

- [M1: Design clusters for CRM/ERP/Hotel Booking/Sports/AI SaaS/Banking/E-commerce/Multi-Tenant SaaS — ingress, services, deployments, configmaps, secrets, monitoring, autoscaling](./Phase-31-Enterprise-Architecture/01-enterprise-architecture.md)

</details>

<details>
<summary><b>Phase 32 — Production Operations</b> ✅</summary>

- [M1: Upgrade clusters, backup etcd (concepts), DR planning, rolling updates, rollbacks, blue/green (concepts), canary (concepts), troubleshooting](./Phase-32-Production-Operations/01-production-operations.md)

</details>

<details>
<summary><b>Phase 33 — Troubleshooting</b> ✅</summary>

- [M1: Diagnose CrashLoopBackOff, ImagePullBackOff, Pending pods, Failed scheduling, OOMKilled, DNS issues, ingress errors, storage problems, network policies, service discovery issues](./Phase-33-Troubleshooting/01-troubleshooting.md)

</details>

## 🔗 Related Courses

- [Docker Mastery](../docker-course/README.md) · [Linux Mastery](../linux-course/README.md)
- [Python Mastery](../python-course/README.md)
- [Django Mastery](../django-course/README.md) · [FastAPI Mastery](../fastapi-course/README.md)
- [PostgreSQL Mastery](../postgres-course/README.md) · [Redis Mastery](../redis-course/README.md)
- [Next.js Mastery](../nextjs-course/README.md) · [React Mastery](../react-course/README.md)
- Interview prep: [Python](../Python-Interview/README.md) · [Django](../Django-Interview/README.md) · [FastAPI](../FastAPI-Interview/README.md) · [TypeScript](../TypeScript-Interview/README.md) · [React](../React-Interview/README.md) · [Next.js](../Next-Interview/README.md) · [PostgreSQL](../PostgreSQL-Interview/README.md)

## 🤝 Contributing

Edit a lesson, improve an analogy, add an exercise, and open a PR. See
[STYLE.md](./STYLE.md) and [CONTRIBUTING.md](./CONTRIBUTING.md).

## 📄 License

MIT — learn freely, teach freely.
