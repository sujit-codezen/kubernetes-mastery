#!/usr/bin/env bash
# Practice 25.1 — Helm: generate a minimal chart skeleton and render it with `helm template`.
# Every line is commented. Exits 0 regardless of whether helm is installed.

set -u  # Treat unset variables as an error (safe scripting habit).

# Part 1 — Worked example: create a temp dir to hold the chart.
TMPDIR=$(mktemp -d)  # Unique temp directory; nothing is left in the repo.
echo "Working in temp dir: $TMPDIR"

CHART="$TMPDIR/mychart"  # Define the chart root path.
mkdir -p "$CHART/templates"  # Charts keep rendered manifests under templates/.

# Write Chart.yaml with chart metadata.
cat > "$CHART/Chart.yaml" <<'EOF'
apiVersion: v2
name: mychart
description: A minimal Helm chart for practice
version: 0.1.0
appVersion: "1.0"
EOF

# Write values.yaml with overridable defaults.
cat > "$CHART/values.yaml" <<'EOF'
image: nginx
replicas: 2
servicePort: 80
EOF

# Write templates/deployment.yaml using Go templating referencing values.
cat > "$CHART/templates/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}-web
spec:
  replicas: {{ .Values.replicas }}
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: {{ .Values.image }}
          ports:
            - containerPort: {{ .Values.servicePort }}
EOF

# Write templates/service.yaml also driven by values.
cat > "$CHART/templates/service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}-web
spec:
  selector:
    matchLabels:
      app: web
  ports:
    - port: {{ .Values.servicePort }}
      targetPort: {{ .Values.servicePort }}
EOF

# Part 2 — YOUR TURN: add a new value and template it in deployment.yaml.
echo "--- Generated Helm chart skeleton ---"
find "$CHART" -type f | sort
echo "--- Chart.yaml ---"; cat "$CHART/Chart.yaml"
echo "--- values.yaml ---"; cat "$CHART/values.yaml"

# Render with helm template if helm exists; else print a friendly note.
if command -v helm >/dev/null 2>&1; then
  echo "--- helm found: rendering chart with 'helm template' ---"
  helm template myrelease "$CHART" || true
else
  echo "--- helm not installed: skipping 'helm template'. ---"
  echo "Install helm to render. Chart files are printed above for review."
fi

# Clean up the temp dir.
rm -rf "$TMPDIR"

exit 0  # Always succeed.
