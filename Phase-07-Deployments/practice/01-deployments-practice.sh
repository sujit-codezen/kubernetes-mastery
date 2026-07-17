#!/usr/bin/env bash
# ============================================================================
# Phase 07 / Module 01 — Deployments (practice)
# Objective: Generate a Deployment YAML (strategy: RollingUpdate) to a temp dir
#            and validate it with a client-side dry run.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a Deployment with a RollingUpdate strategy
# ----------------------------------------------------------------------------

# Write a Deployment managing a ReplicaSet; rolling update = zero downtime
cat > "$TMPDIR_WORK/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 3
  strategy:
    type: RollingUpdate
    rollingUpdate:
      maxSurge: 1
      maxUnavailable: 0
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
EOF

echo "--- deployment.yaml ---"
cat "$TMPDIR_WORK/deployment.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/deployment.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/deployment.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): rollout & rollback (shown as comments for study)
# ----------------------------------------------------------------------------
# Rollout / rollback commands to try with a real cluster:
#   kubectl apply -f deployment.yaml
#   kubectl set image deployment/web web=nginx:1.26   # trigger rolling update
#   kubectl rollout status deployment/web
#   kubectl rollout history deployment/web
#   kubectl rollout undo deployment/web               # rollback
# YOUR TURN: change the strategy type to Recreate and re-run to compare.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
