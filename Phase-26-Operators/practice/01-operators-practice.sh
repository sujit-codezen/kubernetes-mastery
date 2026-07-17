#!/usr/bin/env bash
# Practice 26.1 — Operators: generate a CRD + a custom resource instance and dry-run them.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a CustomResourceDefinition registering a new "Database" resource type.
cat > "$TMPDIR/crd.yaml" <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: databases.example.com
spec:
  group: example.com
  names:
    kind: Database
    plural: databases
    singular: database
  scope: Namespaced
  versions:
    - name: v1
      served: true
      storage: true
      schema:
        openAPIV3Schema:
          type: object
          properties:
            spec:
              type: object
              properties:
                replicas:
                  type: integer
EOF

# Write a custom resource instance of that new type (what an Operator would reconcile).
cat > "$TMPDIR/database.yaml" <<'EOF'
apiVersion: example.com/v1
kind: Database
metadata:
  name: mydb
spec:
  replicas: 3
EOF

# Part 2 — YOUR TURN: add a new spec field (e.g. storage) and update the CRD schema.
echo "--- Generated CRD + custom resource manifests ---"
cat "$TMPDIR/crd.yaml"
cat "$TMPDIR/database.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/crd.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/database.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
