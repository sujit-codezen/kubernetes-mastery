# Practice 31.1 — Enterprise Architecture on Kubernetes

# Generates a complete e-commerce-style stack (Namespace + ConfigMap + Secret +
# Deployments + Services + Ingress + HPA) into a temp dir, then validates with kubectl.

# Part 1 — worked example: write the full enterprise stack

# Create a temp directory so we leave nothing in the repo
TMPDIR=$(mktemp -d)
echo "Working in: $TMPDIR"

# Namespace isolates the product
cat > "$TMPDIR/00-namespace.yaml" <<'EOF'
apiVersion: v1
kind: Namespace
metadata:
  name: ecommerce
EOF

# ConfigMap for non-secret config
cat > "$TMPDIR/01-configmap.yaml" <<'EOF'
apiVersion: v1
kind: ConfigMap
metadata:
  name: store-config
  namespace: ecommerce
data:
  STORE_NAME: "Acme Shop"
  API_URL: "http://api:8080"
EOF

# Secret for credentials
cat > "$TMPDIR/02-secret.yaml" <<'EOF'
apiVersion: v1
kind: Secret
metadata:
  name: store-secret
  namespace: ecommerce
type: Opaque
stringData:
  DB_PASSWORD: "changeme"
EOF

# Storefront Deployment + Service
cat > "$TMPDIR/03-storefront.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront
  namespace: ecommerce
spec:
  replicas: 2
  selector:
    matchLabels: { app: storefront }
  template:
    metadata:
      labels: { app: storefront }
    spec:
      containers:
        - name: storefront
          image: myrepo/storefront:latest
          ports: [{ containerPort: 80 }]
---
apiVersion: v1
kind: Service
metadata:
  name: storefront
  namespace: ecommerce
spec:
  selector: { app: storefront }
  ports: [{ port: 80, targetPort: 80 }]
EOF

# API Deployment + Service
cat > "$TMPDIR/04-api.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  namespace: ecommerce
spec:
  replicas: 2
  selector:
    matchLabels: { app: api }
  template:
    metadata:
      labels: { app: api }
    spec:
      containers:
        - name: api
          image: myrepo/api:latest
          envFrom:
            - configMapRef: { name: store-config }
            - secretRef: { name: store-secret }
          ports: [{ containerPort: 8080 }]
---
apiVersion: v1
kind: Service
metadata:
  name: api
  namespace: ecommerce
spec:
  selector: { app: api }
  ports: [{ port: 8080, targetPort: 8080 }]
EOF

# Ingress routing to storefront and api
cat > "$TMPDIR/05-ingress.yaml" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: store-ingress
  namespace: ecommerce
spec:
  rules:
    - host: shop.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service: { name: storefront, port: { number: 80 } }
          - path: /api
            pathType: Prefix
            backend:
              service: { name: api, port: { number: 8080 } }
EOF

# HPA autoscaling the storefront on CPU
cat > "$TMPDIR/06-hpa.yaml" <<'EOF'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: storefront-hpa
  namespace: ecommerce
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: storefront
  minReplicas: 2
  maxReplicas: 10
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
EOF

# Part 2 — YOUR TURN: validate everything, or print if kubectl is missing

# Only attempt validation when kubectl exists AND a cluster is reachable.
# A client dry-run still fetches the OpenAPI schema from the API server, so
# without a cluster we fall back to printing the manifest with a friendly note.
if command -v kubectl >/dev/null 2>&1 && kubectl cluster-info >/dev/null 2>&1; then
  echo "Validating enterprise stack with kubectl client dry-run..."
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    kubectl apply --dry-run=client -o yaml -f "$f"
  done
else
  echo "kubectl unavailable or no cluster reachable — printing generated enterprise stack manifests:"
  echo "(install kubectl + a cluster, or use --dry-run=client, to validate syntax)"
  for f in "$TMPDIR"/*.yaml; do
    echo "--- $f ---"
    cat "$f"
  done
fi

# Always exit successfully (teaching material)
exit 0
