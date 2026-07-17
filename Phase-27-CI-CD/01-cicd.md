# Module 27.1 — CI/CD with Kubernetes

🎯 **Learning Objective**
Wire a GitHub Actions pipeline that builds a container image, pushes it to a registry, and
deploy it to Kubernetes using rolling updates and rollbacks.

---

📖 **Theory**

CI/CD means **Continuous Integration** (build + test on every commit) and
**Continuous Deployment** (ship to the cluster automatically). A typical flow:

1. `git push` triggers GitHub Actions.
2. The workflow builds an image and tags it with the commit SHA.
3. It pushes the image to a registry (Docker Hub, GHCR, ECR...).
4. It applies the new manifest (or patches the image tag) to the cluster.

Kubernetes performs a **rolling deployment** by default: it starts new pods, waits for
their readiness probe, then terminates old pods — zero downtime. `kubectl rollout undo`
reverts to the previous ReplicaSet.

💡 **Analogy**
CI/CD is a conveyor belt: code goes in one end, a finished, running feature comes out the
other. The rolling update swaps boxes on the shelf without ever emptying it.

---

✍️ **Code Example**

A minimal workflow builds, pushes, and dry-applies:

```yaml
# .github/workflows/deploy.yaml
name: deploy
on: [push]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Build image
        run: docker build -t myapp:${{ github.sha }} .
      - name: Push image
        run: docker push myapp:${{ github.sha }}
      - name: Dry-run apply
        run: kubectl apply --dry-run=client -o yaml -f k8s/deploy.yaml
```

Roll back manually when needed:

```bash
kubectl rollout undo deployment/myapp
```

🧪 **Exercise**
1. Run the practice file to generate a real workflow + Deployment manifest.
2. Change the image tag in the workflow to `${{ github.sha }}` and re-run.
3. Simulate a bad deploy, then `kubectl rollout undo deployment/myapp`.

---

✅ **Check Your Understanding**
1. What does a rolling deployment guarantee? (zero-downtime pod swaps)
2. Which command reverts a deployment? (`kubectl rollout undo`)
3. Why tag images with the commit SHA? (immutable, traceable releases)

📝 **Teacher's Notes**
Students often think "push to main = live". Emphasize the dry-run gate and the SHA tag as
the audit trail. Hook: "How would you know exactly what code is running right now?"

---
⬅️ **Prev:** [26.1 — Operators](./../Phase-26-Operators/01-operators.md)
➡️ **Next:** [28.1 — Kubernetes for Python](./../Phase-28-Kubernetes-for-Python/01-kubernetes-python.md)
