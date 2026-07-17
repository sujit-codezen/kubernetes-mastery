# Practice 32.1 — Production Operations

# Generates a canary rollout (two Deployments + a Service selecting both via a
# shared label) into a temp dir, then validates with kubectl client dry-run.

# Part 1 — worked example: write the canary rollout manifests

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# Stable Deployment (current production version)
cat > "$TMPDIR/00-stable.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp-stable
  labels:
    app: myapp
    track: stable
spec:
  replicas: 3
  selector:
    matchLabels: { app: myapp, track: stable }
  template:
    metadata:
      labels: { app: myapp, track: stable }
    spec:
      containers:
        - name: myapp
          image: myrepo/myapp:v1
          ports: [{ containerPort: 8080 }]
EOF

# Canary Deployment (new version, fewer replicas = small traffic slice)
cat > "$TMPDIR/01-canary.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: myapp-canary
  labels:
    app: myapp
    track: canary
spec:
  replicas: 1
  selector:
    matchLabels: { app: myapp, track: canary }
  template:
    metadata:
      labels: { app: myapp, track: canary }
    spec:
      containers:
        - name: myapp
          image: myrepo/myapp:v2
          ports: [{ containerPort: 8080 }]
EOF

# Service selects BOTH via the shared "app: myapp" label (canary gets a small share)
cat > "$TMPDIR/02-service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: myapp
spec:
  selector:
    app: myapp   # matches stable + canary; canary share = 1/(3+1)
  ports:
    - port: 80
      targetPort: 8080
EOF

# Part 2 — YOUR TURN: validate, or print if kubectl is missing.
# Promote the canary later by changing the selector to track: canary only.

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating canary rollout with kubectl client dry-run..."
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    kubectl apply --dry-run=client -o yaml -f "$f"
  done
else
  echo "kubectl unavailable or no cluster reachable — printing generated canary rollout manifests:"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    cat "$f"
  done
fi

# Always exit successfully (teaching material)
exit 0
