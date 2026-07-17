#!/usr/bin/env bash
# Practice 18.1 — Scaling: generate a Deployment + HPA (CPU target) and dry-run it.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Create a unique temporary directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write the Deployment manifest (with resource requests so HPA can compute CPU %).
cat > "$TMPDIR/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: nginx
          resources:
            requests:
              cpu: "100m"
              memory: "64Mi"
            limits:
              cpu: "200m"
              memory: "128Mi"
EOF

# Write the HorizontalPodAutoscaler manifest targeting 50% average CPU.
cat > "$TMPDIR/hpa.yaml" <<'EOF'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: web
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: web
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 50
EOF

# Part 2 — YOUR TURN: try manual scaling or inspect the HPA definition.
echo "--- Generated Deployment + HPA manifests ---"
cat "$TMPDIR/deployment.yaml"
cat "$TMPDIR/hpa.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/deployment.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/hpa.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir so we leave no artifacts behind.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
