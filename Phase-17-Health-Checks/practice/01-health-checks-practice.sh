#!/usr/bin/env bash
# Practice: Phase 17 — Health Checks
# Generates a Deployment with liveness, readiness, and startup probes, dry-run if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifest
TMPDIR=$(mktemp -d)                       # throwaway directory
DEP_FILE="$TMPDIR/deployment.yaml"        # Deployment with all three probe types

# Deployment using startupProbe (exec), livenessProbe (httpGet), readinessProbe (tcpSocket)
cat > "$DEP_FILE" <<'EOF'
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
          image: nginx:1.27
          ports:
            - containerPort: 80
          startupProbe:
            exec:
              command: ["test", "-f", "/tmp/started"]
            periodSeconds: 5
            failureThreshold: 30
          livenessProbe:
            httpGet:
              path: /healthz
              port: 80
            periodSeconds: 10
          readinessProbe:
            tcpSocket:
              port: 80
            periodSeconds: 5
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$DEP_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated Deployment with probes:"
    cat "$DEP_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated Deployment with probes:"
  cat "$DEP_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
