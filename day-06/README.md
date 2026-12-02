# Day 06 — Service Accounts & Short-Lived Impersonation

![Sprint Day](https://img.shields.io/badge/Sprint-Day_06_%2F_21-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Topic](https://img.shields.io/badge/IAM-Service_Accounts-EA4335?style=for-the-badge&logo=google-cloud&logoColor=white)
![Security](https://img.shields.io/badge/Auth-Keyless_Impersonation-34A853?style=for-the-badge&logo=shield&logoColor=white)
![Bash](https://img.shields.io/badge/Shell_Script-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)

---

## 🎯 Learning Objectives

* Understand the difference between **human user identities** and **non-human Service Accounts** (`<name>@<project-id>.iam.gserviceaccount.com`) in Google Cloud IAM.
* Apply **least-privilege resource scoping** by binding `roles/storage.objectViewer` strictly to a single Cloud Storage bucket rather than the entire project.
* Configure and test **short-lived Service Account Impersonation** (`roles/iam.serviceAccountTokenCreator` + `--impersonate-service-account`) without creating or downloading static JSON key files.
* Automate project-wide security hygiene checks with a defensive Bash script (`verify_sa_hygiene.sh`).

---

## 🛠️ What Was Built

* **Single-Purpose Service Account:** Created `gcs-audit-reader@<PROJECT_ID>.iam.gserviceaccount.com` dedicated solely to read-only bucket auditing.
* **Bucket-Scoped IAM Binding:** Bound `roles/storage.objectViewer` exclusively on `gs://ananyaja-<PROJECT_ID>-python`.
* **Keyless Impersonation Workflow:** Verified that impersonating `gcs-audit-reader` allows reading objects (`gcloud storage cat`) while blocking uploads (`storage.objects.create` denied).
* **Key Hygiene Audit Script (`verify_sa_hygiene.sh`):** Loops through every service account in the active GCP project and verifies `0` user-managed JSON keys exist.

---

## ✅ Verification Checklist

- [x] **Service Account Created:** `gcs-audit-reader` exists with a narrow, single-purpose description.
- [x] **Bucket-Only Scope:** `roles/storage.objectViewer` is bound only to the target bucket (`gs://ananyaja-<PROJECT_ID>-python`).
- [x] **Read Allowed via Impersonation:** `gcloud storage cat` succeeds when using `--impersonate-service-account`.
- [x] **Write Blocked via Impersonation:** `gcloud storage cp` fails as expected with `PERMISSION_DENIED` (`storage.objects.create` denied).
- [x] **Zero Static JSON Keys:** Running `./verify_sa_hygiene.sh` reports `0` user-managed keys across all project service accounts.

```bash
chmod 755 verify_sa_hygiene.sh
./verify_sa_hygiene.sh
```

---

## 💡 Key Takeaways

* **Zero Keys on Disk = Zero Key Leaks:** Static `key.json` credentials are one of the top causes of cloud breaches. Short-lived impersonation mints temporary 1-hour tokens in memory and leaves nothing behind to leak in Git.
* **Always Scope IAM to the Resource, Not the Project:** Granting `roles/storage.objectViewer` on a single bucket prevents a compromised script from reading unrelated buckets in the same project.
* **Prove Negative Permissions Too:** Testing that an action *fails* (`PERMISSION_DENIED` on write) is just as important as testing that a read succeeds—it confirms least privilege actually works.