#!/usr/bin/env bash
# ============================================================================
# Phase 06 / Module 01 — ReplicaSets (practice)
# Objective: Generate a ReplicaSet YAML (selector + template) to a temp dir and
#            validate it with a client-side dry run. Scaling shown in comments.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a ReplicaSet that keeps 3 nginx pods
# ----------------------------------------------------------------------------

# Write a ReplicaSet: selector matches the template's labels (the key idea)
cat > "$TMPDIR_WORK/replicaset.yaml" <<'EOF'
apiVersion: apps/v1
kind: ReplicaSet
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 3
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

echo "--- replicaset.yaml ---"
cat "$TMPDIR_WORK/replicaset.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/replicaset.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/replicaset.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): scaling (shown as comments for study)
# ----------------------------------------------------------------------------
# Scaling annotation / commands to try once a cluster is available:
#   kubectl apply -f replicaset.yaml
#   kubectl scale rs web --replicas=5           # scale up
#   kubectl get rs web -o wide                  # desired/actual/current
#   kubectl delete pod web-xxxxx                # watch a replacement appear
# YOUR TURN: change replicas to 5 in the YAML above and re-run to compare output.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
