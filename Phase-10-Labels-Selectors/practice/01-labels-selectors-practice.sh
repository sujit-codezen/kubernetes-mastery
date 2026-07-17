#!/usr/bin/env bash
# Practice: Phase 10 — Labels & Selectors
# Generates a Deployment + Service using matchLabels, then dry-runs if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifests
TMPDIR=$(mktemp -d)                       # throwaway directory
DEP_FILE="$TMPDIR/deployment.yaml"        # Deployment manifest
SVC_FILE="$TMPDIR/service.yaml"           # Service manifest

# Deployment with matchLabels selector and matching template labels
cat > "$DEP_FILE" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  selector:
    matchLabels:
      app: web
      tier: frontend
  replicas: 3
  template:
    metadata:
      labels:
        app: web
        tier: frontend
    spec:
      containers:
        - name: web
          image: nginx:1.27
          ports:
            - containerPort: 80
EOF

# Service that selects the same labels
cat > "$SVC_FILE" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
    tier: frontend
  ports:
    - port: 80
      targetPort: 80
EOF

# Part 2 — YOUR TURN: dry-run or print; also show a label query example
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$DEP_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$SVC_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated Deployment:"
    cat "$DEP_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated Service:"
    cat "$SVC_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
  echo "Example label query you can run on a live cluster:"
  echo "  kubectl get pods -l app=web,tier=frontend"
else
  echo "kubectl not found — generated Deployment:"
  cat "$DEP_FILE"
  echo "---"
  echo "kubectl not found — generated Service:"
  cat "$SVC_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
