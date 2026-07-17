# Module 28.1 — Kubernetes for Python Apps

🎯 **Learning Objective**
Package common Python stacks (Django, FastAPI, Flask) for Kubernetes with correct WSGI/ASGI
servers, health checks, and supporting services (Postgres, Redis, Celery).

---

📖 **Theory**

Python apps run behind a server: **Gunicorn** for Django/Flask (WSGI), **Uvicorn** workers
for FastAPI (ASGI). Wrap them in a Deployment, expose with a Service, and probe with
`/healthz`.

Typical Django stack: Gunicorn + static/media volumes, a **Celery** worker, **Redis** for
the broker/cache, and **PostgreSQL** for data. FastAPI uses Uvicorn with async workers.
Flask is similar to Django but lighter.

Key patterns:
- **ConfigMap** for non-secret config (DB host, redis URL).
- **Secret** for passwords, connection strings.
- **Readiness/liveness probes** so traffic only hits healthy pods.

💡 **Analogy**
The Deployment is the kitchen; Gunicorn/Uvicorn are the cooks; Redis and Postgres are the
pantry and fridge. Probes are the health inspector checking before letting customers in.

---

✍️ **Code Example**

Django served by Gunicorn with probes:

```yaml
containers:
  - name: django
    image: myrepo/django:latest
    command: ["gunicorn"]
    args: ["myproj.wsgi:application", "--bind", "0.0.0.0:8000", "--workers", "3"]
    ports:
      - containerPort: 8000
    readinessProbe:
      httpGet: { path: /healthz, port: 8000 }
```

Celery worker (same image, different command):

```bash
command: ["celery", "-A", "myproj", "worker", "--loglevel=info"]
```

🧪 **Exercise**
1. Run the practice file to generate a full Django stack (ConfigMap + Secret + Postgres +
   Redis + Django + Ingress).
2. Dry-run validate every manifest.
3. Add a second Django replica and re-validate.

---

✅ **Check Your Understanding**
1. Why use Gunicorn for Django but Uvicorn for FastAPI? (WSGI vs ASGI)
2. What does a Celery worker do? (process background/async tasks)
3. Where do DB credentials go? (in a Secret, mounted or env-injected)

📝 **Teacher's Notes**
Beginners confuse static files in Django on K8s — note that `collectstatic` must run and
be served (nginx sidecar or object storage). Hook: "Your laptop dev server ≠ production."

---
⬅️ **Prev:** [27.1 — CI/CD](./../Phase-27-CI-CD/01-cicd.md)
➡️ **Next:** [29.1 — Kubernetes for Frontend](./../Phase-29-Kubernetes-for-Frontend/01-kubernetes-frontend.md)
