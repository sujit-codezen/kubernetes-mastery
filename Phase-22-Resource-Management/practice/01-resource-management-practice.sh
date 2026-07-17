#!/usr/bin/env bash
# Practice 22.1 — Resource Management: Namespace + LimitRange + ResourceQuota + pod with requests/limits.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a Namespace to scope the constraints.
cat > "$TMPDIR/namespace.yaml" <<'EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: team-a
EOF

# Write a LimitRange providing default requests/limits for containers.
cat > "$TMPDIR/limitrange.yaml" <<'EOF'
apiVersion: v1
kind: LimitRange
metadata:
  name: limits
  namespace: team-a
spec:
  limits:
    - type: Container
      default:
        cpu: "200m"
        memory: "256Mi"
      defaultRequest:
        cpu: "100m"
        memory: "128Mi"
EOF

# Write a ResourceQuota capping total resources in the namespace.
cat > "$TMPDIR/resourcequota.yaml" <<'EOF'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: quota
  namespace: team-a
spec:
  hard:
    requests.cpu: "2"
    limits.memory: 1Gi
EOF

# Write a Pod with explicit requests and limits (Burstable QoS).
cat > "$TMPDIR/pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: app
  namespace: team-a
spec:
  containers:
    - name: app
      image: nginx
      resources:
        requests:
          cpu: "100m"
          memory: "128Mi"
        limits:
          cpu: "200m"
          memory: "256Mi"
EOF

# Part 2 — YOUR TURN: set requests == limits to make the pod Guaranteed QoS.
echo "--- Generated Namespace + LimitRange + ResourceQuota + Pod manifests ---"
cat "$TMPDIR/namespace.yaml"
cat "$TMPDIR/limitrange.yaml"
cat "$TMPDIR/resourcequota.yaml"
cat "$TMPDIR/pod.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/namespace.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/limitrange.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/resourcequota.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/pod.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
