#!/usr/bin/env bash
# ============================================================================
# Phase 04 / Module 01 — YAML (practice)
# Objective: Generate a multi-document YAML (ConfigMap + Pod) in a temp dir and
#            validate it with a client-side dry run.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a multi-document YAML (ConfigMap + Pod)
# ----------------------------------------------------------------------------

# Write two objects in one file, separated by `---`
cat > "$TMPDIR_WORK/config-and-pod.yaml" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
  labels:
    app: web
data:
  GREETING: hello
  ENV: dev
---
apiVersion: v1
kind: Pod
metadata:
  name: web
  labels:
    app: web
spec:
  containers:
    - name: web
      image: nginx:1.27
      env:
        - name: GREETING
          valueFrom:
            configMapKeyRef:
              name: app-config
              key: GREETING
      ports:
        - containerPort: 80
EOF

echo "--- config-and-pod.yaml ---"
cat "$TMPDIR_WORK/config-and-pod.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/config-and-pod.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/config-and-pod.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): extend the manifest
# ----------------------------------------------------------------------------
# YOUR TURN: add a `REPLICAS` key to the ConfigMap and mount it as a volume
# instead of an env var, then re-run this script.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
