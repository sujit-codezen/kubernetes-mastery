#!/usr/bin/env bash
# ============================================================================
# Phase 03 / Module 01 — kubectl (practice)
# Objective: Write a kubectl command cheat-sheet to a temp file, then run
#            `kubectl version --client` and `kubectl api-resources` (guarded).
# Every line is commented. Part 1 = worked example, Part 2 = YOUR TURN.
# ============================================================================

set -u

# ---- Temp working directory -------------------------------------------------
TMPDIR_WORK=$(mktemp -d)
echo "Working in temp dir: $TMPDIR_WORK"

# ----------------------------------------------------------------------------
# Part 1 (worked example): a commented kubectl command reference
# ----------------------------------------------------------------------------

# Write a cheat-sheet of the most common kubectl verbs + scoping flags
cat > "$TMPDIR_WORK/kubectl-cheatsheet.txt" <<'EOF'
# kubectl cheat-sheet
# kubectl get pods -A                 # list pods in all namespaces
# kubectl describe pod <name>         # events + conditions
# kubectl logs <pod> -c <container>   # container logs (-f to follow)
# kubectl exec <pod> -- <cmd>         # run a command in a container
# kubectl apply -f file.yaml          # declare desired state
# kubectl delete -f file.yaml         # remove objects
# kubectl edit deploy/<name>          # edit a live object
# kubectl scale rs <name> --replicas=5
# kubectl rollout status deploy/<name>
# kubectl top pods                    # resource usage
# kubectl cp <pod>:/path ./local      # copy files
# kubectl port-forward pod/<p> 8080:80
# kubectl config get-contexts         # list contexts
# kubectl version --client            # client version only
# kubectl api-resources               # resource types
# kubectl explain <resource>          # schema docs
# Scoping: -n <ns>  -l key=val  --context <ctx>
EOF

echo "--- kubectl cheat-sheet ---"
cat "$TMPDIR_WORK/kubectl-cheatsheet.txt"

# Run client-only commands ONLY if kubectl exists
if command -v kubectl >/dev/null 2>&1; then
  echo "kubectl found — running safe client commands..."
  kubectl version --client
  kubectl api-resources
else
  echo "NOTE: kubectl not installed. Install it (see Phase 02) and re-run."
fi

# ----------------------------------------------------------------------------
# Part 2 (YOUR TURN): add your own commands to the cheat-sheet
# ----------------------------------------------------------------------------
# YOUR TURN: append a command you find useful (e.g. `kubectl get events --sort-by=.lastTimestamp`)
# and re-run this script.

rm -rf "$TMPDIR_WORK"
echo "Done. Temp dir removed."

exit 0
