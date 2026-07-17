# Module 8.1 — Services

🎯 **Learning Objective**
Expose and discover workloads with Services: ClusterIP, NodePort, LoadBalancer, and
ExternalName; plus service discovery via DNS, Endpoints, and selectors.

---

📖 **Theory**

Pods are ephemeral (new IPs on restart), so you can't rely on Pod IPs. A **Service**
gives a stable virtual IP + DNS name that load-balances across matching Pods.

**Types**:
- `ClusterIP` (default) — reachable only inside the cluster.
- `NodePort` — exposes the Service on a port (30000–32767) of every node.
- `LoadBalancer` — provisions a cloud load balancer (on EKS/AKS/GKE).
- `ExternalName` — maps the Service to an external DNS name (CNAME).

A Service finds Pods via the same **selector** idea: any Pod with matching labels
becomes an **Endpoint**. Inside the cluster, `my-svc.my-namespace.svc.cluster.local`
resolves via CoreDNS.

💡 **Analogy**
A Service is the company's main phone number (stable) that rings whatever receptionist
(Pod) is currently at a desk. Pods come and go; the number stays. `NodePort` is also
publishing that number in the public phone book; `LoadBalancer` hires an operator to
distribute incoming calls.

---

✍️ **Code Example** — ClusterIP + NodePort selecting a Deployment:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: web
spec:
  type: ClusterIP
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
spec:
  type: NodePort
  selector:
    app: web
  ports:
    - port: 80
      targetPort: 80
      nodePort: 30080
```

🧪 **Exercise**
1. Create the Deployment from Phase 7, then these Services, and `curl` the ClusterIP.
2. Run `kubectl get endpoints web` to see which Pods are backing it.
3. Run the practice file to generate both Services and dry-run them.

---

✅ **Check Your Understanding**
1. Why can't you rely on a Pod's IP for stable communication?
2. What is the default Service type, and what is it reachable from?
3. How does a Service know which Pods to send traffic to?
4. When would you use ExternalName?

📝 **Teacher's Notes**
The selector→Endpoints chain is the "aha": a Service with no matching Pods has empty
Endpoints and silently fails. Mention CoreDNS for service discovery. Hook: "You created
a Service but `curl` times out — first command to check?" (`kubectl get endpoints`.)

---
⬅️ **Prev:** [7.1 — Deployments](./../Phase-07-Deployments/01-deployments.md)
➡️ **Next:** [9.1 — Namespaces](./../Phase-09-Namespaces/01-namespaces.md)
