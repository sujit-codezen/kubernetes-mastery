# Module 30.1 — AI Workloads on Kubernetes

🎯 **Learning Objective**
Run AI services on Kubernetes: a FastAPI inference API, Ollama, a vector DB, Redis, Postgres,
GPU scheduling concepts, and batch inference Jobs.

---

📖 **Theory**

AI workloads on K8s mix **online** (serving API) and **offline** (batch) patterns:

- **FastAPI AI API**: wraps a model (e.g. via `transformers` or Ollama) and serves
  predictions. Add probes and scale horizontally.
- **Ollama**: runs LLMs locally in a container; expose it as a Service.
- **Vector database**: stores embeddings for semantic search (e.g. Qdrant/Weaviate).
- **Redis + PostgreSQL**: cache and persistent metadata.
- **GPU workloads**: request `nvidia.com/gpu` resources; the scheduler places pods on GPU
  nodes (nodes need the device plugin + drivers).
- **Batch inference**: a **Job** processes a dataset and exits when done.

💡 **Analogy**
The FastAPI pod is the waiter taking orders; Ollama is the chef; the vector DB is the
recipe book; a GPU is the special oven only certain chefs can use; the Job is a catering
shift that ends when the event is over.

---

✍️ **Code Example**

A batch inference Job:

```yaml
apiVersion: batch/v1
kind: Job
metadata: { name: batch-infer }
spec:
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: infer
          image: myrepo/infer:latest
          command: ["python", "run_inference.py"]
```

Requesting a GPU in a Deployment:

```yaml
resources:
  limits:
    nvidia.com/gpu: 1
```

🧪 **Exercise**
1. Run the practice file to generate a FastAPI AI stack + batch Job + Redis/Postgres.
2. Dry-run validate all manifests.
3. Add a GPU limit to the FastAPI Deployment and re-validate.

---

✅ **Check Your Understanding**
1. What is the difference between a Deployment and a Job for AI? (long-running vs finite)
2. How do you request a GPU? (resources.limits.nvidia.com/gpu: 1)
3. What stores embeddings? (a vector database)

📝 **Teacher's Notes**
GPUs are scarce — emphasize `restartPolicy: Never` for Jobs and node selectors/taints for
GPU pools. Hook: "How do you run 10,000 inferences without burning a server all night?"

---
⬅️ **Prev:** [29.1 — Kubernetes for Frontend](./../Phase-29-Kubernetes-for-Frontend/01-kubernetes-frontend.md)
➡️ **Next:** [31.1 — Enterprise Architecture](./../Phase-31-Enterprise-Architecture/01-enterprise-architecture.md)
