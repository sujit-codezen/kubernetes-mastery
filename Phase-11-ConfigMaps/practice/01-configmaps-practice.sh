#!/usr/bin/env bash
# Practice: Phase 11 — ConfigMaps
# Generates a ConfigMap (literal data) + a Pod consuming it as env and as a volume.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifests
TMPDIR=$(mktemp -d)                       # throwaway directory
CM_FILE="$TMPDIR/configmap.yaml"          # ConfigMap manifest
POD_FILE="$TMPDIR/pod.yaml"               # Pod manifest

# ConfigMap holding two literal config values
cat > "$CM_FILE" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: app-config
data:
  LOG_LEVEL: info
  PORT: "8080"
EOF

# Pod that reads LOG_LEVEL as an env var and mounts the whole ConfigMap as files
cat > "$POD_FILE" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
spec:
  containers:
    - name: app
      image: myapp:1.0
      env:
        - name: LOG_LEVEL
          valueFrom:
            configMapKeyRef:
              name: app-config
              key: LOG_LEVEL
      volumeMounts:
        - name: cfg
          mountPath: /etc/config
  volumes:
    - name: cfg
      configMap:
        name: app-config
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$CM_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$POD_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated ConfigMap:"
    cat "$CM_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated Pod:"
    cat "$POD_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated ConfigMap:"
  cat "$CM_FILE"
  echo "---"
  echo "kubectl not found — generated Pod:"
  cat "$POD_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
