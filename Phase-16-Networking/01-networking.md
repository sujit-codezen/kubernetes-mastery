# Module 16.1 — Networking

🎯 **Learning Objective**
Understand how Kubernetes networking works — pod/cluster networking, the **CNI**
plugin, DNS-based service discovery, and **NetworkPolicies** for traffic control.

---

📖 **Theory**

Kubernetes imposes a few networking rules by default:
- **Every Pod gets its own IP** and can talk to every other Pod directly (no NAT
  between Pods on most setups).
- **Nodes can reach Pods** and vice versa.
- **Cluster networking** is implemented by a **CNI** (Container Network Interface)
  plugin — e.g. Calico, Cilium, Flannel. The CNI assigns Pod IPs and wires up
  routes; without it, Pods stay in `Pending`.

**DNS**: each Service gets a DNS name `<service>.<namespace>.svc.cluster.local`,
so Pods discover each other by name, not IP. CoreDNS provides this.

By default *all* Pod-to-Pod traffic is allowed. A **NetworkPolicy** is a
firewall rule (allowlist) that restricts which Pods can talk to which. It requires a
CNI that supports policies (Calico/Cilium do; Flannel does not).

💡 **Analogy**
The CNI is the city's road network — it lays streets so every house (Pod) has an
address and can be reached. NetworkPolicy is the neighborhood gate that only lets
deliveries from approved houses through.

---

✍️ **Code Example** — NetworkPolicy allowing traffic only from labeled Pods:
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-frontend, namespace: default }
spec:
  podSelector:
    matchLabels: { app: db }
  policyTypes: [Ingress]
  ingress:
    - from:
        - podSelector:
            matchLabels: { app: frontend }
      ports:
        - protocol: TCP
          port: 5432
```

🧪 **Exercise**
1. Apply the NetworkPolicy above (assumes `app=db` and `app=frontend` Pods exist).
2. Confirm a `frontend` Pod can reach `db:5432` but others cannot.
3. Run the practice file to generate and dry-run the manifests.

---

✅ **Check Your Understanding**
1. What assigns Pod IPs and wires routes? (the CNI plugin)
2. What is a Service's DNS name format? (`<svc>.<ns>.svc.cluster.local`)
3. Is Pod-to-Pod traffic blocked by default? (no — wide open until a NetworkPolicy)
4. What does a NetworkPolicy require to actually enforce? (a CNI that supports policies)

📝 **Teacher's Notes**
Demystify the "every Pod has an IP" model — it's the opposite of Docker's port
mapping. Stress that NetworkPolicy is allowlist and needs a policy-capable CNI;
students often add one on Flannel and see no effect. Show DNS resolution with
`nslookup <svc>` from a Pod.

---
⬅️ **Prev:** [15.1 — Ingress](./../Phase-15-Ingress/01-ingress.md)
➡️ **Next:** [17.1 — Health Checks](./../Phase-16-Networking/01-networking.md)
