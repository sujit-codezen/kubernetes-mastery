# Module 25.1 — Helm

🎯 **Learning Objective**
Package Kubernetes applications with Helm charts — using values, templates,
releases, dependencies, upgrades, and rollbacks — to deploy consistently.

---

📖 **Theory**

**Helm** is the package manager for Kubernetes. A **chart** is a versioned bundle
of templates + default **values**.

Key files in a chart:
- `Chart.yaml` — chart metadata (name, version, apiVersion).
- `values.yaml` — default configuration overridable at install time.
- `templates/` — Go-template manifests rendered with values.

**Releases** are named, tracked installations. Manage them with:
```bash
helm install myapp ./chart
helm upgrade myapp ./chart
helm rollback myapp 1
helm uninstall myapp
```

**Dependencies** declare other charts in `Chart.yaml` (`dependencies:`).

💡 **Analogy**
A chart is a recipe box; `values.yaml` is the "serve 2 / serve 4" dial; a release
is the cooked meal on a specific table; rollback is reheating last night's dinner.

---

✍️ **Code Example** — minimal chart structure:
```
mychart/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── deployment.yaml
    └── service.yaml
```
`deployment.yaml` uses templating like `image: {{ .Values.image }}`.

🧪 **Exercise**
1. Run `practice/01-helm-practice.sh` to generate a chart skeleton and render it.
2. Try `helm install demo ./mychart --dry-run` on a live cluster.

---

✅ **Check Your Understanding**
1. What does `values.yaml` do? (provides overridable defaults)
2. What is a Helm release? (a tracked, named installation)
3. How do you undo a bad upgrade? (`helm rollback`)

📝 **Teacher's Notes**
Show `helm template` to reveal rendered YAML — it demystifies templating. Warn
that `helm upgrade` without `--atomic` won't auto-rollback. Ask: "Why template
instead of copy-paste YAML?"

---
⬅️ **Prev:** [24.1 — Logging](./../Phase-24-Logging/01-logging.md)
➡️ **Next:** [26.1 — Operators](./../Phase-26-Operators/01-operators.md)
