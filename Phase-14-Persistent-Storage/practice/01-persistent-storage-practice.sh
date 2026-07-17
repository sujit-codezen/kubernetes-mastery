#!/usr/bin/env bash
# Practice: Phase 14 — Persistent Storage
# Generates a StorageClass + PVC + Pod using the PVC, then dry-runs if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifests
TMPDIR=$(mktemp -d)                       # throwaway directory
SC_FILE="$TMPDIR/storageclass.yaml"       # StorageClass manifest
PVC_FILE="$TMPDIR/pvc.yaml"               # PersistentVolumeClaim manifest
POD_FILE="$TMPDIR/pod.yaml"               # Pod using the PVC

# StorageClass describing fast SSD storage (manual provisioning in this example)
cat > "$SC_FILE" <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast-ssd
provisioner: kubernetes.io/no-provisioner
reclaimPolicy: Delete
volumeBindingMode: WaitForFirstConsumer
EOF

# PVC requesting 1Gi with RWO access via the fast-ssd class
cat > "$PVC_FILE" <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: data-pvc
spec:
  storageClassName: fast-ssd
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 1Gi
EOF

# Pod that mounts the claim at /data
cat > "$POD_FILE" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: storage-demo
spec:
  containers:
    - name: app
      image: busybox:1.36
      command: ["sleep", "3600"]
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: data-pvc
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$SC_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$PVC_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$POD_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated StorageClass:"
    cat "$SC_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated PVC:"
    cat "$PVC_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated Pod:"
    cat "$POD_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated StorageClass:"
  cat "$SC_FILE"
  echo "---"
  echo "kubectl not found — generated PVC:"
  cat "$PVC_FILE"
  echo "---"
  echo "kubectl not found — generated Pod:"
  cat "$POD_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
