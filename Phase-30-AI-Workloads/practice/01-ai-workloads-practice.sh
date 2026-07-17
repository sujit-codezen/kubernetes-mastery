# Practice 30.1 — AI Workloads on Kubernetes

# Generates a FastAPI AI Deployment/Service + a batch inference Job + Redis/Postgres
# pair into a temp dir, then validates with kubectl client dry-run.

# Part 1 — worked example: write the AI workload manifests

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# FastAPI AI inference API (Deployment + Service)
cat > "$TMPDIR/00-fastapi-ai.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ai-api
spec:
  replicas: 2
  selector:
    matchLabels: { app: ai-api }
  template:
    metadata:
      labels: { app: ai-api }
    spec:
      containers:
        - name: ai-api
          image: myrepo/ai-api:latest
          command: ["uvicorn"]
          args: ["app:app", "--host", "0.0.0.0", "--port", "8000"]
          ports:
            - containerPort: 8000
          readinessProbe:
            httpGet: { path: /health, port: 8000 }
            initialDelaySeconds: 5
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: ai-api
spec:
  selector: { app: ai-api }
  ports:
    - port: 80
      targetPort: 8000
EOF

# Batch inference Job (finite, runs then completes)
cat > "$TMPDIR/01-batch-job.yaml" <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-inference
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: infer
          image: myrepo/infer:latest
          command: ["python", "run_inference.py"]
EOF

# Redis + PostgreSQL supporting pair
cat > "$TMPDIR/02-redis-postgres.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
spec:
  replicas: 1
  selector:
    matchLabels: { app: redis }
  template:
    metadata:
      labels: { app: redis }
    spec:
      containers:
        - name: redis
          image: redis:7
          ports: [{ containerPort: 6379 }]
---
apiVersion: v1
kind: Service
metadata:
  name: redis
spec:
  selector: { app: redis }
  ports: [{ port: 6379, targetPort: 6379 }]
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
spec:
  replicas: 1
  selector:
    matchLabels: { app: postgres }
  template:
    metadata:
      labels: { app: postgres }
    spec:
      containers:
        - name: postgres
          image: postgres:16
          ports: [{ containerPort: 5432 }]
---
apiVersion: v1
kind: Service
metadata:
  name: postgres
spec:
  selector: { app: postgres }
  ports: [{ port: 5432, targetPort: 5432 }]
EOF

# Part 2 — YOUR TURN: validate, or print if kubectl is missing

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating AI workload manifests with kubectl client dry-run..."
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    kubectl apply --dry-run=client -o yaml -f "$f"
  done
else
  echo "kubectl unavailable or no cluster reachable — printing generated AI workload manifests:"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    cat "$f"
  done
fi

# Always exit successfully (teaching material)
exit 0
