# Module 3.1 — kubectl

🎯 **Learning Objective**
Use `kubectl` to inspect and manage cluster objects: get, describe, logs, exec, apply,
delete, and more — plus namespaces, labels, selectors, and contexts.

---

📖 **Theory**

`kubectl` is your primary CLI to the API Server. The general shape is:

```bash
kubectl <verb> <resource> [name] [flags]
```

**Most-used verbs**:
- `get` — list objects (`kubectl get pods`)
- `describe` — detailed info + events (`kubectl describe pod web`)
- `logs` — container output (`kubectl logs web -f`)
- `exec` — run a command in a container (`kubectl exec web -- ls /`)
- `apply` / `delete` — create/update or remove from a manifest
- `edit` — edit a live object in your editor
- `scale` / `rollout` — change replica count / deployment rollouts
- `top` — CPU/memory usage
- `cp` — copy files to/from a pod
- `port-forward` — tunnel a local port to a pod
- `config` — manage kubeconfig contexts
- `version` / `api-resources` / `explain` — cluster & schema info

**Scoping flags**:
- `-n <namespace>` — target a namespace
- `-l key=value` — filter by label selector
- `--context` — switch between clusters

💡 **Analogy**
`kubectl` is the remote control for your TV (the cluster). `get` is the channel
guide, `describe` is the info button, `exec` is leaning over to press a button on
the set itself, and `apply` is programming the DVR with what you want recorded.

---

✍️ **Code Example**:
```bash
kubectl get pods -n default -l app=web        # filter by label + namespace
kubectl describe pod web                      # events & conditions
kubectl logs web -c sidecar -f                # follow a specific container
kubectl exec web -- sh -c "cat /etc/hostname" # run inside the container
kubectl port-forward pod/web 8080:80          # localhost:8080 -> pod:80
```

🧪 **Exercise**
1. Run `kubectl get pods -A` to see all namespaces.
2. Try `kubectl explain deployment.spec.replicas`.
3. Run the practice file — it writes a command cheat-sheet and runs
   `kubectl version --client` + `kubectl api-resources` if available.

---

✅ **Check Your Understanding**
1. What is the difference between `get` and `describe`?
2. How do you run a command inside a running container?
3. What does `-l app=web` do, and what must exist on the object?
4. How would you forward local port 9000 to a pod's port 8080?

📝 **Teacher's Notes**
The biggest beginner hurdle is *namespaces* and *labels* — show `kubectl get pods -A`
early. Remind them `exec` needs the container running. Hook: "Which command shows you
*why* a pod is stuck Pending?" (describe — look at Events.)

---
⬅️ **Prev:** [2.1 — Installation](./../Phase-02-Installation/01-installation.md)
➡️ **Next:** [4.1 — YAML](./../Phase-04-YAML/01-yaml.md)
