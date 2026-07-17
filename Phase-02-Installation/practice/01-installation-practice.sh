#!/usr/bin/env bash
# ============================================================================
# Phase 02 / Module 01 — Installation (practice)
# Objective: Write a Kind cluster manifest to a temp dir and dry-run create it,
#            then print install commands for every installation option.
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a multi-node Kind cluster manifest
# ----------------------------------------------------------------------------

# Write a Kind cluster definition (1 control-plane + 2 workers)
cat > "$TMPDIR_WORK/kind-cluster.yaml" <<'EOF'
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
  - role: control-plane
  - role: worker
  - role: worker
EOF

echo "--- kind-cluster.yaml ---"
cat "$TMPDIR_WORK/kind-cluster.yaml"

# Validate the Kind config ONLY if the kind CLI is present
if command -v kind >/dev/null 2>&1; then
  echo "kind found — dry-run creating the cluster (no real cluster made)..."
  kind create cluster --config "$TMPDIR_WORK/kind-cluster.yaml" --dry-run >/dev/null 2>&1 \
    && echo "kind config is valid" || echo "kind dry-run reported an issue"
else
  echo "NOTE: kind not installed. Printing the manifest for reference above."
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): install-command cheat sheet for every option
# ----------------------------------------------------------------------------

# Print one-line install commands for each installation path (study reference)
cat <<'EOF'
# --- Installation options (pick one) ---
# Local / lightweight:
#   brew install kind            # then: kind create cluster --config kind-cluster.yaml
#   brew install minikube        # then: minikube start
#   brew install k3d             # then: k3d cluster create mycluster
#   curl -sfL https://get.k3s.io | sh   # k3s (single binary)
# Bare-metal:
#   curl -fsSL https://pkgs.k8s.io/.../apt-key... ; apt-get install kubeadm kubelet kubectl
# Managed cloud (CLI installers):
#   aws eksctl  : brew install eksctl ; eksctl create cluster
#   az aks      : az aks create --resource-group rg --name myaks
#   gcloud gke  : gcloud container clusters create mygke
EOF

# YOUR TURN: uncomment and run one local installer above, then `kubectl get nodes`.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
