# Module 15.1 — Ingress

🎯 **Learning Objective**
Expose your Services to the outside world with an **Ingress** resource, using host
and path-based routing and TLS, and understand the role of the Ingress controller.

---

📖 **Theory**

A **Service** of type `LoadBalancer` gives each service its own IP — expensive and
hard to manage. An **Ingress** is a smarter layer-7 (HTTP/HTTPS) router: one entry
point that fans out to many Services based on **host** and **path** rules.

An **Ingress controller** (e.g. **NGINX Ingress**) is the actual workload that
reads Ingress objects and configures a reverse proxy. You must install one; Ingress
objects alone do nothing.

A typical Ingress:
- Routes `foo.example.com/` to one Service and `bar.example.com/api` to another.
- Terminates **TLS** by referencing a `kubernetes.io/tls` Secret.
- Supports path types: `Prefix`, `Exact`, `ImplementationSpecific`.

💡 **Analogy**
An Ingress is the hotel reception desk. Guests (requests) arrive at one front door;
the receptionist reads the name/room (host/path) and directs each to the right
elevator (Service).

---

✍️ **Code Example** — Ingress with host + path rules + TLS, plus a backing Service:
```yaml
apiVersion: v1
kind: Service
metadata: { name: web }
spec:
  selector: { app: web }
  ports: [{ port: 80, targetPort: 80 }]
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web-ingress
  annotations:
    nginx.ingress.kubernetes.io/rewrite-target: /
spec:
  tls:
    - hosts: [foo.example.com]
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
                port: { number: 80 }
```

🧪 **Exercise**
1. Install an NGINX Ingress controller (e.g. via helm or the static manifest).
2. Apply the Service + Ingress above (create `foo-tls` Secret first).
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. Why use Ingress instead of many LoadBalancer Services? (one IP, cheaper, L7 routing)
2. What component actually implements the routing? (an Ingress controller, e.g. NGINX)
3. What Secret type holds the cert for TLS termination? (`kubernetes.io/tls`)
4. What are the three path types? (`Prefix`, `Exact`, `ImplementationSpecific`)

📝 **Teacher's Notes**
The biggest gotcha: students create an Ingress but nothing happens because no
controller is installed. Make "controller required" the headline. Clarify Ingress is
HTTP/HTTPS only (not TCP) — use a Service of type LoadBalancer/NodePort for raw TCP.

---
⬅️ **Prev:** [14.1 — Persistent Storage](./../Phase-14-Persistent-Storage/01-persistent-storage.md)
➡️ **Next:** [16.1 — Networking](./../Phase-15-Ingress/01-ingress.md)
