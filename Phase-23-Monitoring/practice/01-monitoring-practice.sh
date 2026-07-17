#!/usr/bin/env bash
# Practice 23.1 — Monitoring: generate Deployment + Service (metrics port) and show guarded kubectl top.
# Every line is commented. Exits 0 regardless of whether kubectl/cluster is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a Deployment exposing an http metrics/serving port.
cat > "$TMPDIR/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: exporter
spec:
  replicas: 1
  selector:
    matchLabels:
      app: exporter
  template:
    metadata:
      labels:
        app: exporter
    spec:
      containers:
        - name: exporter
          image: nginx
          ports:
            - containerPort: 80
              name: http
EOF

# Write a Service that fronts the exporter for scraping/monitoring.
cat > "$TMPDIR/service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: exporter
spec:
  selector:
    matchLabels:
      app: exporter
  ports:
    - port: 80
      targetPort: http
EOF

# Part 2 — YOUR TURN: add a real /metrics exporter image and re-run.
echo "--- Generated Deployment + Service manifests ---"
cat "$TMPDIR/deployment.yaml"
cat "$TMPDIR/service.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/deployment.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/service.yaml" || true
  # Show kubectl top only if a cluster is reachable; guard with a quick check.
  echo "--- attempting guarded 'kubectl top' (needs a live cluster + Metrics Server) ---"
  kubectl top pods >/dev/null 2>&1 && kubectl top pods || echo "No cluster/Metrics Server reachable — that's fine for this practice."
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
