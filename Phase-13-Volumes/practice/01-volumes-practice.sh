#!/usr/bin/env bash
# Practice: Phase 13 — Volumes
# Generates a Pod using emptyDir + ConfigMap + Secret volumes, then dry-runs if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifest
TMPDIR=$(mktemp -d)                       # throwaway directory
POD_FILE="$TMPDIR/pod.yaml"               # Pod manifest using three volume types

# Pod combining emptyDir (scratch), configMap and secret volumes
cat > "$POD_FILE" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: vol-demo
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - name: scratch
          mountPath: /scratch
        - name: cfg
          mountPath: /etc/config
        - name: creds
          mountPath: /etc/secrets
          readOnly: true
  volumes:
    - name: scratch
      emptyDir: {}
    - name: cfg
      configMap:
        name: app-config
    - name: creds
      secret:
        secretName: db-creds
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$POD_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated Pod manifest:"
    cat "$POD_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated Pod manifest:"
  cat "$POD_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
