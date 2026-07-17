#!/usr/bin/env bash
# Practice 21.1 — Security: generate a secure pod (securityContext) + NetworkPolicy and dry-run.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a Pod with a hardened security context (non-root, drop all capabilities).
cat > "$TMPDIR/pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  labels:
    app: secure-app
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    capabilities:
      drop: ["ALL"]
  containers:
    - name: app
      image: nginx
EOF

# Write a NetworkPolicy that denies all ingress/egress to the selected pod.
cat > "$TMPDIR/networkpolicy.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all
  namespace: default
spec:
  podSelector:
    matchLabels:
      app: secure-app
  policyTypes: ["Ingress", "Egress"]
EOF

# Part 2 — YOUR TURN: allow ingress from a specific namespace label.
echo "--- Generated secure Pod + NetworkPolicy manifests ---"
cat "$TMPDIR/pod.yaml"
cat "$TMPDIR/networkpolicy.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/pod.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/networkpolicy.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
