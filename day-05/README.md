
# Day 05: CLI Scripting, IAM Hygiene & Batch Storage Operations

![GCP](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/Cloud_Storage-GCS-34A853?style=for-the-badge&logo=google-cloud&logoColor=white)
![Bash](https://img.shields.io/badge/Shell_Script-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![IAM](https://img.shields.io/badge/Security-IAM_Hygiene-EA4335?style=for-the-badge&logo=google-cloud&logoColor=white)
![Status](https://img.shields.io/badge/Status-In_Progress-yellow?style=for-the-badge)

> **Focus:** Automating repeatable Google Cloud Storage checks via defensive Bash scripting (`set -euo pipefail`) while verifying project/bucket IAM access hygiene.

---

## 🎯 Learning Objectives
- Inspect project-level and bucket-level IAM roles to verify least-privilege and non-public bucket access.
- Replace manual, one-off CLI commands with a reusable, error-safe Bash script (`batch_bucket_audit.sh`).
- Validate active project configuration and handle missing or invalid arguments cleanly.

---

## 🏗️ Segregated Bucket Targets

| Purpose | GCS Bucket |
| :--- | :--- |
| Python scripts & pipelines | `gs://<username>-<project_id>-python` |
| SQL & SQLite artifacts | `gs://<username>-<project_id>-sql` |
| Static HTML & web demos | `gs://<username>-<project_id>-html` |

---

## 🛠️ Hands-On Implementation

### 1. Project & Bucket IAM Audit (Read-Only)
Verify active account bindings and ensure buckets do not expose public access (`allUsers` / `allAuthenticatedUsers`):

```bash
# Check project-level IAM bindings
gcloud projects get-iam-policy $(gcloud config get-value project) \
  --flatten="bindings[].members[]" \
  --format="table(bindings.role,bindings.members)"

# Check bucket-level IAM policies
for bucket in \
  gs://<username>-<project_id>-python \
  gs://<username>-<project_id>-sql \
  gs://<username>-<project_id>-html
do
  gcloud storage buckets get-iam-policy "$bucket"
done
```

### 2. Batch Bucket Audit Script (`batch_bucket_audit.sh`)
Make the script executable and run it against your active project:

```bash
chmod +x ~/gcp-21days/day-05/batch_bucket_audit.sh
~/gcp-21days/day-05/batch_bucket_audit.sh
```
## ✅ Verification Checklist
* [x] Verified project-level IAM bindings and Google-managed service agents

* [x] Confirmed no public access bindings (`allUsers`) exist on GCS buckets

* [x] Scanned local repository for stray `.json`, `.pem`, or `.env*` secret files

* [ ] Executed `batch_bucket_audit.sh` and verified exit/error handling

## 💡 Key Takeaways
* **Defensive Shell Scripting:** Using `set -euo pipefail` stops scripts immediately on errors, unset variables, or failed pipes instead of silently continuing.

* **Audit Before Automating:** Confirming IAM permissions and checking for stray local credentials keeps automation scripts safe before scaling up to batch uploads or BigQuery loads.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.
