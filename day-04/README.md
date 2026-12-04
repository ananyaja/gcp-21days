# Day 04: Object Metadata, `rsync` Synchronization & Soft-Delete Recovery

![GCP](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/Cloud_Storage-GCS-34A853?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Shell](https://img.shields.io/badge/Cloud_Shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)
![Sprint](https://img.shields.io/badge/Sprint-Day_04_of_21_(Merged_4%2B5)-blue?style=for-the-badge)

> **Focus:** Managing object-level metadata, synchronizing local workspaces with Google Cloud Storage (GCS) using `gcloud storage rsync`, and recovering accidentally deleted objects via Soft Delete.

---

## 🎯 Learning Objectives
- Attach, inspect, and update **custom metadata** on GCS objects for auditability and pipeline tagging.
- Synchronize local project directories with segregated GCS buckets (`python`, `sql`, `html`) using **`gcloud storage rsync`**.
- Understand how **Soft Delete** protects objects from accidental deletion and practice restoring deleted files.

---

## 🏗️ Bucket Architecture Used

| Purpose | GCS Bucket |
| :--- | :--- |
| Python scripts & pipelines | `gs://<username>-<project_id>-python` |
| SQL & SQLite artifacts | `gs://<username>-<project_id>-sql` |
| Static HTML & web demos | `gs://<username>-<project_id>-html` |

---

## 🛠️ Hands-On Commands

### 1. Set & Inspect Custom Object Metadata
Tag objects with custom key-value pairs (such as author, stage, or sprint day) without re-uploading the file:

```bash
# Attach custom metadata to an existing object
gcloud storage objects update gs://<username>-<project_id>-python/script.py \
  --custom-metadata="sprint_day=day04,env=dev,owner=<username>"

# Verify object metadata
gcloud storage objects describe gs://<username>-<project_id>-python/script.py \
  --format="yaml(name,contentType,metadata)"
```
### 2. Synchronize Local Files with `gcloud storage rsync`
Sync only new or modified files instead of copying everything manually:

```Bash

# Dry run first to preview changes safely
gcloud storage rsync ./local-python gs://<username>-<project_id>-python \
  --recursive --dry-run

# Execute sync
gcloud storage rsync ./local-python gs://<username>-<project_id>-python \
  --recursive
```

### 3. Test Deletion & Soft-Delete Recovery
Simulate an accidental deletion and restore the object from its soft-deleted state:

```Bash
# 1. Delete an object
gcloud storage rm gs://<username>-<project_id>-python/script.py

# 2. List soft-deleted objects to find the generation number
gcloud storage ls --soft-deleted gs://<username>-<project_id>-python/

# 3. Restore using the exact generation ID (replace <GENERATION>)
gcloud storage restore gs://<username>-<project_id>-python/script.py#<GENERATION>
```
## ✅ Verification Checklist
* [x] Custom metadata applied and verified via gcloud storage objects describe

* [x] gcloud storage rsync --dry-run reviewed before executing live sync

* [x] Soft-deleted object located with --soft-deleted and successfully restored

* [x] No credentials, keys, or sensitive data stored in the repository

## 💡 Key Takeaways
* **Metadata is cheap documentation:** Custom metadata helps track lineage, versions, and ownership directly on cloud objects.

* **Always --dry-run before rsync:** Especially when using --delete-unmatched-destination-objects, a dry run prevents accidental wipes.

* **Soft Delete is a safety net, not a backup strategy:** It protects against short-term accidental deletions within the retention window (default 7 days).

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.
