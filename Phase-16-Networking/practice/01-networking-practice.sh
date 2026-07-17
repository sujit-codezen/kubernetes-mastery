#!/usr/bin/env bash
# Practice: Phase 16 — Networking
# Generates a NetworkPolicy (allow from labeled Pods) + explains CNI in comments.
# Dry-runs if kubectl exists. Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifest
TMPDIR=$(mktemp -d)                       # throwaway directory
NP_FILE="$TMPDIR/networkpolicy.yaml"      # NetworkPolicy manifest

# NOTE on CNI: the Container Network Interface plugin (Calico, Cilium, Flannel, ...)
# is what assigns Pod IPs and creates the overlay routes. NetworkPolicy enforcement
# only works with a CNI that supports it (Calico/Cilium), not plain Flannel.

# NetworkPolicy: only Pods labeled app=frontend may reach app=db on TCP 5432
cat > "$NP_FILE" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-frontend
  namespace: default
spec:
  podSelector:
    matchLabels:
      app: db
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: frontend
      ports:
        - protocol: TCP
          port: 5432
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$NP_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated NetworkPolicy:"
    cat "$NP_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
    echo "CNI reminder: a policy-capable CNI (Calico/Cilium) is required to enforce this."
  fi
else
  echo "kubectl not found — generated NetworkPolicy:"
  cat "$NP_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
  echo "CNI reminder: a policy-capable CNI (Calico/Cilium) is required to enforce this."
fi

exit 0
