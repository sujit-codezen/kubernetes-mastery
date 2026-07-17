#!/usr/bin/env bash
# Practice: Phase 09 — Namespaces
# Generates a Namespace manifest + a Pod scoped to it, then dry-runs if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: build a temp dir and write the manifests
TMPDIR=$(mktemp -d)                       # create a throwaway directory
NS_FILE="$TMPDIR/namespace.yaml"          # path for the Namespace manifest
POD_FILE="$TMPDIR/pod.yaml"               # path for the Pod manifest

# Write the Namespace definition
cat > "$NS_FILE" <<'EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: dev-team
EOF

# Write a Pod that is explicitly scoped to the dev-team namespace
cat > "$POD_FILE" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: hello
  namespace: dev-team
  labels:
    app: hello
spec:
  containers:
    - name: hello
      image: nginx:1.27
      ports:
        - containerPort: 80
EOF

# Part 2 — YOUR TURN: validate with kubectl if available, else print the manifest
if command -v kubectl >/dev/null 2>&1; then
  # kubectl present: attempt a client-side dry run (works without a live cluster
  # on most setups). If it fails (e.g. no API server reachable), fall back to
  # printing the manifest so the script still exits 0.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$NS_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$POD_FILE" 2>/dev/null; then
    : # dry run succeeded; manifests already printed
  else
    echo "kubectl dry-run needs a reachable cluster — here is the Namespace manifest:"
    cat "$NS_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — here is the Pod manifest:"
    cat "$POD_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  # kubectl missing: just show what would be applied
  echo "kubectl not found — here is the generated Namespace manifest:"
  cat "$NS_FILE"
  echo "---"
  echo "kubectl not found — here is the generated Pod manifest:"
  cat "$POD_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
