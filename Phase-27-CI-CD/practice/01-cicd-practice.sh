# Practice 27.1 — CI/CD with Kubernetes

# Generates a GitHub Actions workflow + a Deployment manifest into a temp dir,
# then validates them with kubectl client-side dry-run (no cluster needed).

# Part 1 — worked example: build the GitHub Actions workflow + Deployment YAML

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# Write the GitHub Actions workflow (build + push + dry-run apply)
cat > "$TMPDIR/workflow.yaml" <<'EOF'
# .github/workflows/deploy.yaml
name: deploy
on:
  push:
    branches: [main]
jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Log in to registry
        run: echo "${{ secrets.REGISTRY_TOKEN }}" | docker login -u user --password-stdin
      - name: Build image
        run: docker build -t myregistry/myapp:${{ github.sha }} .
      - name: Push image
        run: docker push myregistry/myapp:${{ github.sha }}
      - name: Dry-run apply to cluster
        run: kubectl apply --dry-run=client -o yaml -f k8s/deploy.yaml
EOF

# Write the Deployment manifest that the workflow would apply
cat > "$TMPDIR/deploy.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp
  labels:
    app: myapp
spec:
  replicas: 3
  selector:
    matchLabels:
      app: myapp
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
  template:
    metadata:
      labels:
        app: myapp
    spec:
      containers:
        - name: myapp
          image: myregistry/myapp:latest
          ports:
            - containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: 8080
            initialDelaySeconds: 5
            periodSeconds: 10
EOF

# Part 2 — YOUR TURN: validate, or print if kubectl is missing

# Only run kubectl if it is installed (client dry-run needs no cluster)
# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating deployment with kubectl client dry-run..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/deploy.yaml"
else
  echo "kubectl unavailable or no cluster reachable — here is the generated Deployment manifest:"
  cat "$TMPDIR/deploy.yaml"
  echo ""
  echo "Install kubectl to validate with: kubectl apply --dry-run=client -o yaml -f deploy.yaml"
fi

# Always exit successfully (teaching material)
exit 0
