#!/usr/bin/env bash
# ============================================================================
# Phase 01 / Module 01 — Orchestration Fundamentals (practice)
# Objective: Generate a high-level `kubectl explain` cheat note, plus a tiny
#            pod YAML, and validate it with a client-side dry run (no cluster).
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u   # treat unset variables as an error (safer teaching scripts)

# ---- Create a temp working directory (nothing is left in the repo) ----------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a cheat note + a tiny pod manifest
# ----------------------------------------------------------------------------

# Write a short, human-readable cheat note about the big ideas of Kubernetes
cat > "$TMPDIR_WORK/cheat-note.txt" <<'EOF'
# Kubernetes Orchestration — Cheat Note
# - Kubernetes (K8s) is a container orchestrator.
# - Control plane = brain (API Server, etcd, Scheduler, Controllers).
# - Worker nodes  = muscle (kubelet, kube-proxy, container runtime).
# - Declarative: you set DESIRED STATE; a reconciliation loop fixes reality.
# - kubectl = CLI that talks to the API Server.
# - kubectl explain <resource> prints the schema (needs no cluster).
EOF

# Write a minimal, valid Pod manifest (the smallest deployable unit)
cat > "$TMPDIR_WORK/tiny-pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: tiny-pod
  labels:
    app: tiny
spec:
  containers:
    - name: tiny
      image: nginx:1.27
      ports:
        - containerPort: 80
EOF

echo "--- cheat note ---"
cat "$TMPDIR_WORK/cheat-note.txt"
echo "--- tiny-pod.yaml ---"
cat "$TMPDIR_WORK/tiny-pod.yaml"

# Validate with a client-side dry run ONLY if kubectl exists on this machine
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/tiny-pod.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/tiny-pod.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): edit the pod below and re-run this script
# ----------------------------------------------------------------------------
# YOUR TURN: change the image tag (e.g. nginx:1.26) or add a second container,
# then re-run `bash 01-orchestration-fundamentals-practice.sh`.
# Tip: try `kubectl explain pod.spec.containers` to explore the schema.

# Clean up the temp directory so the repo stays pristine
rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
