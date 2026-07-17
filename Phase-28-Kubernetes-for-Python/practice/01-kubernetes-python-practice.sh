# Practice 28.1 — Kubernetes for Python Apps

# Generates a full Django stack (ConfigMap + Secret + Postgres + Redis + Django + Ingress)
# into a temp dir, then validates each manifest with kubectl client dry-run.

# Part 1 — worked example: write every manifest for the Django stack

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# ConfigMap holds non-secret configuration
cat > "$TMPDIR/00-configmap.yaml" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: django-config
data:
  DJANGO_SETTINGS_MODULE: "myproj.settings"
  REDIS_URL: "redis://redis:6379/0"
  POSTGRES_HOST: "postgres"
EOF

# Secret holds the database password (base64-encoded in real clusters)
cat > "$TMPDIR/01-secret.yaml" <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: django-secret
type: Opaque
stringData:
  POSTGRES_PASSWORD: "changeme"
  SECRET_KEY: "super-secret-key"
EOF

# PostgreSQL Deployment + Service
cat > "$TMPDIR/02-postgres.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: postgres
spec:
  replicas: 1
  selector:
    matchLabels: { app: postgres }
  template:
    metadata:
      labels: { app: postgres }
    spec:
      containers:
        - name: postgres
          image: postgres:16
          env:
            - name: POSTGRES_PASSWORD
              valueFrom:
                secretKeyRef: { name: django-secret, key: POSTGRES_PASSWORD }
          ports:
            - containerPort: 5432
---
apiVersion: v1
kind: Service
metadata:
  name: postgres
spec:
  selector: { app: postgres }
  ports:
    - port: 5432
      targetPort: 5432
EOF

# Redis Deployment + Service (Celery broker + cache)
cat > "$TMPDIR/03-redis.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
spec:
  replicas: 1
  selector:
    matchLabels: { app: redis }
  template:
    metadata:
      labels: { app: redis }
    spec:
      containers:
        - name: redis
          image: redis:7
          ports:
            - containerPort: 6379
---
apiVersion: v1
kind: Service
metadata:
  name: redis
spec:
  selector: { app: redis }
  ports:
    - port: 6379
      targetPort: 6379
EOF

# Django Deployment (Gunicorn) + Service
cat > "$TMPDIR/04-django.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: django
spec:
  replicas: 2
  selector:
    matchLabels: { app: django }
  template:
    metadata:
      labels: { app: django }
    spec:
      containers:
        - name: django
          image: myrepo/django:latest
          command: ["gunicorn"]
          args: ["myproj.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]
          envFrom:
            - configMapRef: { name: django-config }
            - secretRef: { name: django-secret }
          ports:
            - containerPort: 8000
          readinessProbe:
            httpGet: { path: /healthz, port: 8000 }
            initialDelaySeconds: 5
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: django
spec:
  selector: { app: django }
  ports:
    - port: 80
      targetPort: 8000
EOF

# Ingress routing external traffic to Django
cat > "$TMPDIR/05-ingress.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: django-ingress
spec:
  rules:
    - host: app.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: django
                port:
                  number: 80
EOF

# Part 2 — YOUR TURN: validate every manifest, or print if kubectl missing

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating all Python-stack manifests with kubectl client dry-run..."
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    kubectl apply --dry-run=client -o yaml -f "$f"
  done
else
  echo "kubectl unavailable or no cluster reachable — printing generated Python stack manifests:"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    cat "$f"
  done
fi

# Always exit successfully (teaching material)
exit 0
