#!/usr/bin/env bash
# Practice 19.1 — Jobs: generate a Job + CronJob and dry-run them.
# Every line is commented. Exits 0 regardless of whether kubectl is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold our manifests.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

# Write a one-shot Job that runs a batch import command.
cat > "$TMPDIR/job.yaml" <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-import
spec:
  completions: 1
  template:
    metadata:
      labels:
        app: batch-import
    spec:
      restartPolicy: Never
      containers:
        - name: importer
          image: busybox
          command: ["sh", "-c", "echo importing && sleep 5"]
EOF

# Write a CronJob that runs a backup every day at 02:00.
cat > "$TMPDIR/cronjob.yaml" <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-backup
spec:
  schedule: "0 2 * * *"
  jobTemplate:
    spec:
      template:
        metadata:
          labels:
            app: nightly-backup
        spec:
          restartPolicy: OnFailure
          containers:
            - name: backup
              image: busybox
              command: ["sh", "-c", "echo backing up"]
EOF

# Part 2 — YOUR TURN: change the schedule or command and re-run.
echo "--- Generated Job + CronJob manifests ---"
cat "$TMPDIR/job.yaml"
cat "$TMPDIR/cronjob.yaml"

# Validate with kubectl client-side dry-run if kubectl exists; else print a note.
if command -v kubectl >/dev/null 2>&1; then
  echo "--- kubectl found: running client-side dry-run (no cluster needed) ---"
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/job.yaml" || true
  kubectl apply --dry-run=client -o yaml -f "$TMPDIR/cronjob.yaml" || true
else
  echo "--- kubectl not installed: skipping dry-run. ---"
  echo "Install kubectl to validate. Manifest is printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
