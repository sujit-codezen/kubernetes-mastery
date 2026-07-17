# Module 19.1 — Jobs & CronJobs

🎯 **Learning Objective**
Run batch and scheduled tasks in Kubernetes using Jobs and CronJobs, and know the
difference between one-shot and recurring workloads.

---

📖 **Theory**

**Jobs** run one or more pods to completion. They are ideal for batch processing
like data imports or report generation:
```bash
kubectl create job hello --image=busybox -- echo "done"
```
A Job succeeds once its pods exit 0 the required number of times
(`completions`, `parallelism` control this).

**CronJobs** schedule Jobs on a repeating schedule using cron syntax:
```bash
kubectl create cronjob backup --image=busybox --schedule="*/5 * * * *" -- echo backup
```
The `schedule` field uses standard 5-field cron (`minute hour day month weekday`).

**Batch vs long-running**: Deployments keep services *always* running; Jobs run
until *done*. Use Jobs for finite work, Deployments for servers.

💡 **Analogy**
A Deployment is a 24/7 coffee shop. A Job is a one-time catering order. A
CronJob is the same catering order placed automatically every Monday at 9am.

---

✍️ **Code Example** — a Job and a CronJob:
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: batch-import
spec:
  completions: 1
  template:
    metadata:
      labels: { app: batch-import }
    spec:
      restartPolicy: Never
      containers:
        - name: importer
          image: busybox
          command: ["sh", "-c", "echo importing && sleep 5"]
---
apiVersion: batch/v1
kind: CronJob
metadata:
  name: nightly-backup
spec:
  schedule: "0 2 * * *"
  jobTemplate:
    spec:
      template:
        metadata:
          labels: { app: nightly-backup }
        spec:
          restartPolicy: OnFailure
          containers:
            - name: backup
              image: busybox
              command: ["sh", "-c", "echo backing up"]
```

🧪 **Exercise**
1. Run `practice/01-jobs-practice.sh` to generate and dry-run both manifests.
2. Inspect created jobs with `kubectl get jobs` on a live cluster.

---

✅ **Check Your Understanding**
1. When does a Job succeed? (its pods complete successfully)
2. What does the CronJob `schedule: "0 2 * * *"` mean? (daily at 02:00)
3. Why must Job pods set `restartPolicy`? (Jobs define their own restart behavior)

📝 **Teacher's Notes**
`restartPolicy` is required and only `Never`/`OnFailure` are allowed for Jobs —
this trips students up. Ask: "What would happen with a long-running server as a
Job?"

---
⬅️ **Prev:** [18.1 — Scaling](./../Phase-18-Scaling/01-scaling.md)
➡️ **Next:** [20.1 — RBAC](./../Phase-20-RBAC/01-rbac.md)
