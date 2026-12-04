# Day 06 — Service Accounts & Short-Lived Impersonation

![Sprint Day](https://img.shields.io/badge/Sprint-Day_06_%2F_21-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![GCP IAM](https://img.shields.io/badge/GCP-IAM_%26_Service_Accounts-34A853?style=for-the-badge&logo=google-cloud&logoColor=white)
![Shell Script](https://img.shields.io/badge/Bash-Audit_Script-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)

> **TL;DR for Learners:** Instead of downloading risky `key.json` files for scripts and apps, create a single-purpose **Service Account**, scope its permissions to **one bucket**, and borrow its identity temporarily with `--impersonate-service-account`.

---

## 🎯 Learning Objectives

* **Separate Human vs. Machine Identities:** Understand how a non-human **Service Account** (`<name>@<project-id>.iam.gserviceaccount.com`) differs from your personal Google login.
* **Enforce Bucket-Scoped Least Privilege:** Bind `roles/storage.objectViewer` strictly to a **single Cloud Storage bucket** rather than granting project-wide access.
* **Use Keyless Impersonation:** Authenticate as a Service Account using short-lived, in-memory tokens (`--impersonate-service-account`) with **zero static JSON key files** on disk.
* **Automate Security Hygiene:** Run a defensive Bash script (`verify_sa_hygiene.sh`) to verify that no service account in the project holds leaked or forgotten user-managed keys.

---

## 🚀 Try It Yourself (5-Minute Interactive Cloud Shell Lab)

Want to test how keyless impersonation works in your own GCP sandbox? Open **Google Cloud Shell** and follow these 4 interactive steps.

### Step 1: Set Up Your Variables & Create a Single-Purpose Service Account
```bash
export PROJECT_ID=$(gcloud config get-value project)
export SA_NAME="gcs-audit-reader"
export SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
export BUCKET_NAME="your-existing-bucket-name"   # Replace with one of your GCS buckets

# Create a dedicated read-only Service Account
gcloud iam service-accounts create "$SA_NAME" \
  --display-name="GCS Read-Only Audit Service Account" \
  --description="Least-privilege identity for read-only bucket auditing"
```

### Step 2: Grant Read Access on ONE Bucket Only (Not Project-Wide!)
```bash
# Bind objectViewer strictly to the target bucket
gcloud storage buckets add-iam-policy-binding "gs://${BUCKET_NAME}" \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/storage.objectViewer"

# Allow your personal user account to temporarily impersonate this Service Account
export USER_EMAIL=$(gcloud config get-value account)
gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" \
  --member="user:${USER_EMAIL}" \
  --role="roles/iam.serviceAccountTokenCreator"
```
*(Wait ~30 seconds for IAM changes to propagate.)*

### Step 3: Interactive Experiment — Test Allowed vs. Denied Actions
Run these two commands to see least privilege enforced live:

```bash
# ✅ EXPERIMENT A (Should SUCCEED): List objects acting as the Service Account
gcloud storage ls "gs://${BUCKET_NAME}" \
  --impersonate-service-account="$SA_EMAIL"

# ❌ EXPERIMENT B (Should FAIL with PERMISSION_DENIED): Try uploading a file
echo "hello" > /tmp/test_upload.txt
gcloud storage cp /tmp/test_upload.txt "gs://${BUCKET_NAME}/test_upload.txt" \
  --impersonate-service-account="$SA_EMAIL"
rm -f /tmp/test_upload.txt
```
> **What to observe:** Even though *your personal account* owns the project, impersonating `gcs-audit-reader` blocks `storage.objects.create`—proving your script cannot accidentally overwrite or upload data.

### Step 4: Run the Automated Key Hygiene Audit (`verify_sa_hygiene.sh`)
```bash
chmod 755 verify_sa_hygiene.sh
./verify_sa_hygiene.sh
```
**Expected Output:**
```text
=== Service Account & Key Hygiene Audit (your-project-id) ===
SERVICE ACCOUNT                                         USER-MANAGED KEYS
---------------                                         -----------------
gcs-audit-reader@your-project-id.iam.gserviceaccount.com 0
```

---

## 🧠 Quick Interactive Self-Check (Test Your Understanding)

Try answering these 3 quick questions before peeking at the solutions:

<details>
<summary><strong>1. Why is <code>--impersonate-service-account</code> safer than downloading a <code>key.json</code> file?</strong></summary>
<p>Static JSON keys remain valid for years unless manually rotated and are easily leaked in Git commits or laptops. Impersonation generates a short-lived (1-hour) OAuth token in memory and leaves zero credentials on disk.</p>
</details>

<details>
<summary><strong>2. Why did we run <code>gcloud storage buckets add-iam-policy-binding</code> instead of <code>gcloud projects add-iam-policy-binding</code>?</strong></summary>
<p>Binding at the <strong>bucket level</strong> restricts the Service Account to that single bucket. Binding at the project level would grant read access to <em>every</em> bucket in the project, violating least privilege.</p>
</details>

<details>
<summary><strong>3. What role did your personal user account need in order to borrow the Service Account's identity?</strong></summary>
<p><code>roles/iam.serviceAccountTokenCreator</code> granted specifically on that target Service Account.</p>
</details>

---

## ✅ Verification Checklist

* [x] **Service Account Created:** `gcs-audit-reader` exists with a clear, single-purpose description.
* [x] **Bucket-Only Scope:** `roles/storage.objectViewer` is bound exclusively to one target bucket (`gs://ananyaja-<PROJECT_ID>-python`).
* [x] **Read Allowed via Impersonation:** `gcloud storage ls` / `cat` succeeds with `--impersonate-service-account`.
* [x] **Write Blocked via Impersonation:** `gcloud storage cp` fails as expected with `PERMISSION_DENIED` (`storage.objects.create` denied).
* [x] **Zero Static JSON Keys:** Running `./verify_sa_hygiene.sh` reports `0` user-managed keys across all project service accounts.

---

## 💡 Key Takeaways

* **Zero Keys on Disk = Zero Key Leaks:** Always prefer short-lived impersonation (locally) or attached service accounts (on Cloud Run / Compute Engine) over downloaded JSON key files.
* **Scope IAM to the Narrowest Resource:** Always attach roles to the specific bucket, dataset, or service—not the entire project.
* **Test Both "Allow" and "Deny":** Confirming that unauthorized writes fail with `PERMISSION_DENIED` is the true proof that least privilege is working.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.