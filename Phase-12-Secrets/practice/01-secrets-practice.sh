#!/usr/bin/env bash
# Practice: Phase 12 — Secrets
# Generates an Opaque Secret (stringData) + a Pod mounting it, then dry-runs if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifests
TMPDIR=$(mktemp -d)                       # throwaway directory
SEC_FILE="$TMPDIR/secret.yaml"            # Secret manifest
POD_FILE="$TMPDIR/pod.yaml"               # Pod manifest

# Opaque Secret using stringData (plaintext; k8s encodes on write)
cat > "$SEC_FILE" <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: db-creds
type: Opaque
stringData:
  username: admin
  password: S3cr3t
EOF

# Pod that mounts the Secret as a read-only volume
cat > "$POD_FILE" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: db-client
spec:
  containers:
    - name: db-client
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - name: creds
          mountPath: /etc/secrets
          readOnly: true
  volumes:
    - name: creds
      secret:
        secretName: db-creds
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$SEC_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$POD_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated Secret:"
    cat "$SEC_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated Pod:"
    cat "$POD_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated Secret:"
  cat "$SEC_FILE"
  echo "---"
  echo "kubectl not found — generated Pod:"
  cat "$POD_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
