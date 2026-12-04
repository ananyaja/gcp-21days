# Day 5 Study Guide: GCP IAM, Storage Hygiene & Linux 


Permissions

**Sprint:** `gcp-21days` — Day 5  
**Subject:** Cloud Security & System Administration  
**Topics Covered:**
* Public Access Roles & IAM Principals (`allUsers` vs. `allAuthenticatedUsers`)
* IAM Resource Hierarchy & Policy Inheritance
* Cloud Storage Access Hygiene & Uniform Bucket-Level Access (UBLA)
* Linux File Permissions (`chmod`) & Least-Privilege Scripting

---

## Summary
This reference guide consolidates the core identity, access management, and file permission concepts from Day 5 of `gcp-21days`. It clarifies how public principals interact with IAM roles, how allow policies inherit down the Google Cloud resource hierarchy, and how Linux `chmod` permissions enforce least privilege on local audit scripts.

---

## Key Concepts

* **Separation of Principal and Permission (IAM):** In Google Cloud IAM, *who* has access (the principal, such as `allUsers`) is completely separate from *what* they can do (the role, such as `roles/storage.objectViewer`). Granting `roles/storage.objectViewer` allows reading and downloading object contents without granting permission to modify or delete them.
* **Public Principals (`allUsers` vs. `allAuthenticatedUsers`):** Both identifiers represent broad public exposure, not different permission levels. `allUsers` covers anyone on the internet (authenticated or unauthenticated), whereas `allAuthenticatedUsers` covers anyone signed into any Google account worldwide. Neither should be attached to internal buckets.
* **IAM Policy Inheritance:** Google Cloud resources follow a strict hierarchy (`Organization → Folder → Project → Bucket/Resource`). IAM allow policies are **additive and inherited downward**—a role granted at the project level automatically applies to every Cloud Storage bucket inside that project, even if the bucket's own IAM policy has no direct bindings for that user.
* **Uniform Bucket-Level Access (UBLA):** Enabling UBLA disables legacy object-level Access Control Lists (ACLs), ensuring that access to every object in a bucket is governed consistently and predictably by IAM policies alone.
* **Least Privilege via Predefined Roles:** Basic roles (`roles/owner`, `roles/editor`, `roles/viewer`) span thousands of permissions across all services. Replacing them with narrow predefined roles (e.g., `roles/storage.objectViewer` or `roles/storage.objectAdmin`) limits the blast radius if credentials are compromised.
* **Linux Octal Permissions (`chmod`):** File permissions are divided into Owner (`u`), Group (`g`), and Others (`o`), where Read = `4`, Write = `2`, and Execute = `1`. Using `755` (`rwxr-xr-x`) lets others view and run a script without modifying it, `644` (`rw-r--r--`) makes config files read-only for others, and `777` (`rwxrwxrwx`) is unsafe because any local user can alter executable code.

---

## Repo Verification Commands (CLI Reference)

Use these commands to reproduce the Day 5 audit checks in Cloud Shell or a local terminal:

```bash
# 1. Inspect project-level IAM bindings (check for overly broad primitive roles)
gcloud projects get-iam-policy $(gcloud config get-value project) \
  --flatten="bindings[].members" \
  --format="table(bindings.role, bindings.members)"

# 2. Verify Uniform Bucket-Level Access (UBLA) is enabled on a bucket
gcloud storage buckets describe gs://YOUR_BUCKET_NAME \
  --format="value(iamConfiguration.uniformBucketLevelAccess.enabled)"

# 3. Enable UBLA on an existing bucket if disabled
gcloud storage buckets update gs://YOUR_BUCKET_NAME --uniform-bucket-level-access

# 4. Audit bucket-level IAM policy for public exposure (allUsers / allAuthenticatedUsers)
gcloud storage buckets get-iam-policy gs://YOUR_BUCKET_NAME

# 5. Enforce least-privilege Linux permissions on scripts and configs
chmod 755 batch_bucket_audit.sh   # Owner: rwx | Group & Others: r-x
chmod 644 config.json             # Owner: rw- | Group & Others: r--
ls -l batch_bucket_audit.sh config.json
```

---

## Vocabulary List

* **`roles/storage.objectViewer`:** A predefined IAM role that grants permissions to view object metadata and read/download object data, without allowing uploads, overwrites, or deletions.
* **`allUsers`:** A special IAM principal identifier representing anyone on the internet, including unauthenticated visitors.
* **`allAuthenticatedUsers`:** A special IAM principal identifier representing any user authenticated with a Google account (not restricted to your organization).
* **IAM Policy Inheritance:** The mechanism by which IAM allow bindings granted on a parent resource (such as a Project) automatically flow down to all child resources (such as Cloud Storage buckets).
* **Uniform Bucket-Level Access (UBLA):** A Cloud Storage security setting that turns off object-level ACLs so only bucket- and project-level IAM policies control access.
* **Least Privilege:** The security principle of granting a user, service account, or script only the minimum permissions required to perform its intended task.
* **`chmod`:** The Linux command used to change file mode bits (read, write, execute) for the file owner, group, and other local users.

---

## Self-Check Questions & Answers

1. **If you assign `roles/storage.objectViewer` to `allUsers` on a Cloud Storage bucket, can visitors download the files, modify them, or only view metadata?**  
   *Answer:* Visitors can read and download the object files as well as view metadata, but they cannot upload, modify, overwrite, or delete anything.

2. **How does `allAuthenticatedUsers` differ from `allUsers`, and why are both considered public exposure in a bucket security audit?**  
   *Answer:* `allUsers` includes everyone on the internet without logging in, while `allAuthenticatedUsers` includes anyone with any free or workspace Google account worldwide. Both expose data outside your organization.

3. **If a user is granted `roles/storage.objectViewer` at the project level, why do they still have read access to a bucket whose bucket-level IAM policy does not list them?**  
   *Answer:* Because Google Cloud IAM allow policies are additive and inherit downward from parent resources (Project) to child resources (Buckets).

4. **Why is enabling Uniform Bucket-Level Access (UBLA) essential before auditing bucket permissions with `gcloud`?**  
   *Answer:* Without UBLA, individual objects can carry legacy ACLs that grant unexpected access even when the bucket's IAM policy looks clean. UBLA disables object ACLs so IAM is the single source of truth.

5. **What permissions do "others" receive under `chmod 755` versus `chmod 644`, and why should `chmod 777` be avoided on shared systems?**  
   *Answer:* Under `chmod 755`, others can read and execute (`r-x`); under `chmod 644`, others can only read (`r--`). `chmod 777` grants write (`w`) permission to everyone, allowing any local user to tamper with executable scripts or sensitive files.
