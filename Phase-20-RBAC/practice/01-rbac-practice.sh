#!/usr/bin/env bash
# Practice 20.1 — RBAC: generate ServiceAccount + Role + RoleBinding (read pods) and dry-run.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a ServiceAccount that represents the workload identity.
cat > "$TMPDIR/serviceaccount.yaml" <<'EOF'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: reader
  namespace: default
EOF

# Write a Role granting read-only access to pods in the namespace.
cat > "$TMPDIR/role.yaml" <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
  namespace: default
rules:
  - apiGroups: [""]
    resources: ["pods"]
    verbs: ["get", "list", "watch"]
EOF

# Write a RoleBinding assigning the Role to the ServiceAccount (least privilege).
cat > "$TMPDIR/rolebinding.yaml" <<'EOF'
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: read-pods
  namespace: default
subjects:
  - kind: ServiceAccount
    name: reader
    namespace: default
roleRef:
  kind: Role
  name: pod-reader
  apiGroup: rbac.authorization.k8s.io
EOF

# Part 2 — YOUR TURN: add a verb (e.g. "delete") and re-run to see the change.
echo "--- Generated ServiceAccount + Role + RoleBinding manifests ---"
cat "$TMPDIR/serviceaccount.yaml"
cat "$TMPDIR/role.yaml"
cat "$TMPDIR/rolebinding.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/serviceaccount.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/role.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/rolebinding.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
