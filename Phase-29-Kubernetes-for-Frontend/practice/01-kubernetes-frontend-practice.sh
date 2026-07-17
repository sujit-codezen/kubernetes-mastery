# Practice 29.1 — Kubernetes for Frontend Apps

# Generates a Next.js SSR stack (Deployment + Service + Ingress) and a static
# React-via-nginx stack into a temp dir, then validates with kubectl dry-run.

# Part 1 — worked example: write both frontend manifests

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# Next.js SSR Deployment + Service + Ingress
cat > "$TMPDIR/00-nextjs.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nextjs
spec:
  replicas: 2
  selector:
    matchLabels: { app: nextjs }
  template:
    metadata:
      labels: { app: nextjs }
    spec:
      containers:
        - name: nextjs
          image: myrepo/nextapp:latest
          command: ["npm"]
          args: ["run", "start"]
          ports:
            - containerPort: 3000
          readinessProbe:
            httpGet: { path: /, port: 3000 }
            initialDelaySeconds: 5
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: nextjs
spec:
  selector: { app: nextjs }
  ports:
    - port: 80
      targetPort: 3000
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: frontend-ingress
spec:
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: nextjs
                port: { number: 80 }
EOF

# Static React build served by nginx
cat > "$TMPDIR/01-react-static.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: react-static
spec:
  replicas: 2
  selector:
    matchLabels: { app: react-static }
  template:
    metadata:
      labels: { app: react-static }
    spec:
      containers:
        - name: react-static
          image: myrepo/react-static:latest
          ports:
            - containerPort: 80
          readinessProbe:
            httpGet: { path: /, port: 80 }
---
apiVersion: v1
kind: Service
metadata:
  name: react-static
spec:
  selector: { app: react-static }
  ports:
    - port: 80
      targetPort: 80
EOF

# Part 2 — YOUR TURN: validate, or print if kubectl is missing

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating frontend manifests with kubectl client dry-run..."
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    kubectl apply --dry-run=client -o yaml -f "$f"
  done
else
  echo "kubectl unavailable or no cluster reachable — printing generated frontend manifests:"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    cat "$f"
  done
fi

# Always exit successfully (teaching material)
exit 0
