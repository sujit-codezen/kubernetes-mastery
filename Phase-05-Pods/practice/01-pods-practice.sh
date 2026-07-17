#!/usr/bin/env bash
# ============================================================================
# Phase 05 / Module 01 — Pods (practice)
# Objective: Generate a Pod with an init container + sidecar to a temp dir and
#            validate it with a client-side dry run.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a pod with init container + sidecar
# ----------------------------------------------------------------------------

# Write a Pod that uses an init container to await a dependency, plus a sidecar
cat > "$TMPDIR_WORK/pod-init-sidecar.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: web
  labels:
    app: web
spec:
  initContainers:
    - name: init-wait
      image: busybox:1.36
      command: ["sh", "-c", "until nslookup db; do echo waiting; sleep 2; done"]
  containers:
    - name: app
      image: nginx:1.27
      ports:
        - containerPort: 80
    - name: sidecar
      image: busybox:1.36
      command: ["sh", "-c", "tail -F /var/log/nginx/access.log"]
  restartPolicy: Always
EOF

echo "--- pod-init-sidecar.yaml ---"
cat "$TMPDIR_WORK/pod-init-sidecar.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/pod-init-sidecar.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/pod-init-sidecar.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): add a shared volume
# ----------------------------------------------------------------------------
# YOUR TURN: add an emptyDir volume shared between `app` and `sidecar` so the
# sidecar can read a heartbeat file written by the app, then re-run.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
