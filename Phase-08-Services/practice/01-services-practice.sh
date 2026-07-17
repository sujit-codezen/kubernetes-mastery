#!/usr/bin/env bash
# ============================================================================
# Phase 08 / Module 01 — Services (practice)
# Objective: Generate a ClusterIP + NodePort Service selecting a Deployment, to a
#            temp dir, and validate it with a client-side dry run.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): ClusterIP + NodePort Services selecting app=web
# ----------------------------------------------------------------------------

# Write two Services (multi-doc) that select Pods labelled app=web
cat > "$TMPDIR_WORK/services.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
  labels:
    app: web
spec:
  type: ClusterIP
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
  labels:
    app: web
spec:
  type: NodePort
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
      nodePort: 30080
EOF

echo "--- services.yaml ---"
cat "$TMPDIR_WORK/services.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/services.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/services.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): add a LoadBalancer or ExternalName Service
# ----------------------------------------------------------------------------
# YOUR TURN: add a third Service of type LoadBalancer (or ExternalName) below the
# NodePort one, then re-run this script to validate it.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
