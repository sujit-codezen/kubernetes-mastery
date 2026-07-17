# STYLE.md — Lesson Design Guide

Every module file follows the **same visual + structural template** so the whole
course reads consistently. Copy this skeleton for new modules.

## Module skeleton

```markdown
# Module NN.X — <Title>

🎯 **Learning Objective**
One or two sentences: what the reader will be able to do after this lesson.

---

📖 **Theory**
Plain-language explanation. Short paragraphs. Use code blocks for anything runnable.

💡 **Analogy**
A real-world metaphor that makes the concept click (e.g. etcd = the cluster's memory).

✍️ **Code Example**
```bash
# minimal, runnable, commented
```

🧪 **Exercise**
A small task the reader must do (write/run/modify something).

✅ **Check Your Understanding**
3–5 quick questions (no answers here — they're for self-check; see InterviewQA).

📝 **Teacher's Notes**
How to explain this to a beginner; common misconceptions; a hook question to ask.

---
⬅️ **Prev:** [link](./prev.md)
➡️ **Next:** [link](./next.md)
```

## Visual conventions
- **Emoji section anchors** (🎯 📖 💡 ✍️ 🧪 ✅ 📝) — instant scannability.
- **Bold labels** for the objective and key terms on first use.
- **`---` horizontal rules** separate major sections.
- **Fenced code blocks** with a language tag (`bash`, `yaml`, `text`).
- **Prev/Next footer** on every module for navigation.

## Practice-file conventions (`practice/NN-*-practice.sh`)
- Every line is commented (this is teaching material).
- Split into **Part 1 (worked example)** and **Part 2 (YOUR TURN)**.
- Always runnable with `bash file.sh` and exits 0.
- The script generates the relevant Kubernetes manifest(s) (`.yaml`) and writes them to a
  temp dir via `mktemp -d` so nothing is left in the repo.
- Then, **only if `kubectl` is installed**, validate the manifest with a client-side dry run
  (`kubectl apply --dry-run=client -o yaml -f file.yaml` or `kubectl create --dry-run=client
  -o yaml ...`). Client dry-run does NOT require a running cluster. If `kubectl` is NOT
  installed, the script prints the generated manifest with a friendly note. Either way the
  script must exit 0.
- Keep the generated YAML realistic and correct (real apiVersion/kind/metadata/spec, real
  ports, probes, resources, labels).
- Use `command -v kubectl` to guard any kubectl invocation.

## Tone
Encouraging, plain, student-to-student. No gatekeeping, no unexplained jargon.
