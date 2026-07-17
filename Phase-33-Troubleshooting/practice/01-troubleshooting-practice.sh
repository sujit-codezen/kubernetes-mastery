# Practice 33.1 — Troubleshooting Kubernetes

# Generates a "broken-on-purpose" pod manifest (bad image + no resources) plus a
# kubectl diagnostic cheat-sheet into a temp dir, then dry-runs the manifest.

# Part 1 — worked example: write a deliberately broken pod + cheat-sheet

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# A pod that will fail: nonexistent image and no resource requests/limits
cat > "$TMPDIR/00-broken-pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: broken-pod
spec:
  containers:
    - name: app
      image: this-image-does-not-exist:latest   # -> ImagePullBackOff
      # NOTE: no resources set -> can also trigger OOMKilled / scheduling issues
      ports:
        - containerPort: 8080
EOF

# Diagnostic cheat-sheet mapping symptoms to kubectl commands
cat > "$TMPDIR/01-diagnose.sh" <<'EOF'
#!/bin/bash
# Kubernetes troubleshooting cheat-sheet
# Symptom                       Command
# CrashLoopBackOff              kubectl logs <pod> --previous
# ImagePullBackOff              kubectl describe pod <pod>
# Pending                       kubectl describe pod <pod>  (check Events + taints)
# OOMKilled                     kubectl get pod <pod> -o yaml  (lastState)
# DNS issues                    kubectl exec <pod> -- nslookup <svc>
# Ingress errors                kubectl describe ingress <name>
# Storage problems              kubectl get pvc ; kubectl describe pvc <name>
# NetworkPolicy blocks          kubectl get netpol ; check pod labels
echo "Run: kubectl get pods && kubectl describe pod <pod> && kubectl logs <pod>"
EOF

# Part 2 — YOUR TURN: validate the broken manifest, or print if kubectl is missing

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Dry-running the broken pod manifest (expect a client-side validation)..."
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/00-broken-pod.yaml"
else
  echo "kubectl unavailable or no cluster reachable — generated manifest in: $TMPDIR"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
fi

# Always exit successfully (teaching material)
exit 0
