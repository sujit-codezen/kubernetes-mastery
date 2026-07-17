# Module 29.1 — Kubernetes for Frontend Apps

🎯 **Learning Objective**
Deploy React, Next.js, static sites, and SSR applications on Kubernetes with the right
serving strategy and ingress routing.

---

📖 **Theory**

Frontends come in two flavors:
- **Static** (React/Vue built bundles): serve the files with **nginx** — no server code.
- **SSR** (Next.js): a Node server renders pages per request, so it needs a running
  container, probes, and a Service.

A static site is just files in an nginx container. An SSR app (Next.js) runs `next start`
and exposes a port; scale it like any backend. Both usually sit behind a single **Ingress**
that also routes `/api` to the backend.

💡 **Analogy**
Static serving is a vending machine (pre-built pages, instant). SSR is a made-to-order
kitchen (builds the page on demand). The Ingress is the host who seats each guest.

---

✍️ **Code Example**

Next.js SSR Deployment behind a Service:

```yaml
containers:
  - name: nextjs
    image: myrepo/nextapp:latest
    command: ["npm"]
    args: ["run", "start"]
    ports:
      - containerPort: 3000
    readinessProbe:
      httpGet: { path: /, port: 3000 }
```

Static React served by nginx:

```dockerfile
FROM nginx:alpine
COPY build/ /usr/share/nginx/html
```

🧪 **Exercise**
1. Run the practice file to generate a Next.js SSR stack + a static nginx React stack.
2. Dry-run validate both.
3. Add the `/api` path to the Ingress pointing at your backend Service.

---

✅ **Check Your Understanding**
1. Why does SSR need a running container but static does not? (server renders per request)
2. What serves a static React build? (nginx with the build/ folder)
3. What routes traffic to both frontend and backend? (a single Ingress with path rules)

📝 **Teacher's Notes**
The biggest confusion: students build a static SPA but expect server routes. Clarify SPA
routing (`try_files`) vs SSR. Hook: "Where does your HTML actually get made?"

---
⬅️ **Prev:** [28.1 — Kubernetes for Python](./../Phase-28-Kubernetes-for-Python/01-kubernetes-python.md)
➡️ **Next:** [30.1 — AI Workloads](./../Phase-30-AI-Workloads/01-ai-workloads.md)
