#!/usr/bin/env bash
# ============================================================================
# Phase 01 / Module 02 — Architecture Components (practice)
# Objective: Render an architecture diagram as comments, then generate a static
#            pod manifest and validate it with a client-side dry run.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): architecture diagram (as comments) + static pod
# ----------------------------------------------------------------------------

# Write an ASCII architecture diagram purely as comments for study
cat > "$TMPDIR_WORK/architecture.txt" <<'EOF'
# Kubernetes Architecture (control plane + node)
#
#   CONTROL PLANE                 WORKER NODE
#   -------------                 -----------
#   API Server  <--- kubectl      kubelet        (runs pods)
#   etcd        (memory)          kube-proxy     (network rules)
#   Scheduler   (assigns nodes)   Container RT   (containerd/CRI-O)
#   Controller Manager            CNI plugin     (pod networking)
#   Cloud Controller Mgr          CSI plugin     (storage)
#
#   Interfaces: CRI (runtime) | CNI (network) | CSI (storage)
EOF

echo "--- architecture diagram ---"
cat "$TMPDIR_WORK/architecture.txt"

# Write a static pod (managed directly by the kubelet, not the scheduler)
cat > "$TMPDIR_WORK/static-pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: static-web
  namespace: kube-system
  labels:
    component: static-web
spec:
  containers:
    - name: web
      image: nginx:1.27
      ports:
        - containerPort: 80
EOF

echo "--- static-pod.yaml ---"
cat "$TMPDIR_WORK/static-pod.yaml"

# Validate with client-side dry run only if kubectl is available
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running client dry-run (no cluster required)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR_WORK/static-pod.yaml"
else
  echo "NOTE: kubectl not installed. Here is the manifest for reference:"
  cat "$TMPDIR_WORK/static-pod.yaml"
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): extend the diagram or change the static pod
# ----------------------------------------------------------------------------
# YOUR TURN: add a second container to the static pod, or label it differently,
# then re-run this script. Try `kubectl explain node` to learn about nodes.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
