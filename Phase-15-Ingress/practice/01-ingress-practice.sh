#!/usr/bin/env bash
# Practice: Phase 15 — Ingress
# Generates an Ingress (host + path rules + TLS) + a backing Service, dry-run if kubectl exists.
# Every line is commented. Always exits 0.

# Part 1 — Worked example: temp dir + manifests
TMPDIR=$(mktemp -d)                       # throwaway directory
SVC_FILE="$TMPDIR/service.yaml"           # backing Service
ING_FILE="$TMPDIR/ingress.yaml"           # Ingress with host/path/TLS rules

# Backing Service that the Ingress routes to
cat > "$SVC_FILE" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
EOF

# Ingress: TLS for foo.example.com + a Prefix path rule to the web Service
cat > "$ING_FILE" <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  tls:
    - hosts:
        - foo.example.com
      secretName: foo-tls
  rules:
    - host: foo.example.com
      http:
        paths:
          - path: /
            pathType: Prefix
            backend:
              service:
                name: web
                port:
                  number: 80
EOF

# Part 2 — YOUR TURN: dry-run or print
if command -v kubectl >/dev/null 2>&1; then
  # Attempt client-side dry run; fall back to printing if no cluster is reachable.
  if kubectl apply --dry-run=client --validate=false -o yaml -f "$SVC_FILE" 2>/dev/null \
     && kubectl apply --dry-run=client --validate=false -o yaml -f "$ING_FILE" 2>/dev/null; then
    : # dry run succeeded
  else
    echo "kubectl dry-run needs a reachable cluster — generated Service:"
    cat "$SVC_FILE"
    echo "---"
    echo "kubectl dry-run needs a reachable cluster — generated Ingress:"
    cat "$ING_FILE"
    echo "Friendly note: point kubectl at a cluster (or kind/minikube) to validate."
  fi
else
  echo "kubectl not found — generated Service:"
  cat "$SVC_FILE"
  echo "---"
  echo "kubectl not found — generated Ingress:"
  cat "$ING_FILE"
  echo "Friendly note: install kubectl to enable client-side dry-run validation."
fi

exit 0
