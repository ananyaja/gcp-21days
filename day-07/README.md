# Day 07: IAM Least-Privilege & Service Account Impersonation

![Sprint Day](https://img.shields.io/badge/Sprint-Day_08_%2F_21-4285F4?style=flat-square&logo=googlecloud&logoColor=white)
![GCP](https://img.shields.io/badge/Google_Cloud-Cloud_Storage-4285F4?style=flat-square&logo=googlecloud&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-CSV_Pipelines-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

## Objective
Implement and verify least-privilege access control in Google Cloud Platform (`industrial-gist-325210`) by creating a dedicated service account, binding a bucket-scoped read-only role (`roles/storage.objectViewer`), validating read vs. write behavior via keyless service account impersonation, and automating cleanup with a defensive Bash trap.

## Architecture & Workflow
```text
Active User (ananyaja19@gmail.com)
   │  [roles/iam.serviceAccountTokenCreator]
   ▼
Service Account (day7-storage-reader@industrial-gist-325210.iam.gserviceaccount.com)
   │  [roles/storage.objectViewer — scoped strictly to TARGET_BUCKET]
   ▼
Cloud Storage Bucket (gs://ananyaja-834815421407-python)
   ├── READ  (gcloud storage ls) ──► ALLOWED
   └── WRITE (gcloud storage cp) ──► DENIED (storage.objects.create)
```
## Prerequisites

- Active GCP project set to `industrial-gist-325210`.
- Existing Cloud Storage bucket (`gs://ananyaja-834815421407-python`).
- Google Cloud Shell or local environment with `gcloud` CLI authenticated (`roles/owner` or IAM + Storage admin permissions).

## Repository Structure

Plaintext

```
day07-iam-least-privilege/
├── day7_iam_least_privilege.sh   # Defensive Bash script with EXIT cleanup trap
└── README.md                     # Documentation, architecture, and verification steps
```

## Execution Steps

1. **Make the script executable:** Bash ``` chmod +x day7_iam_least_privilege.sh ```
2. **Run the verification workflow:** Bash ``` ./day7_iam_least_privilege.sh ```
3. **Optional — Override defaults via environment variables:** Bash ``` PROJECT_ID="industrial-gist-325210" \ TARGET_BUCKET="gs://ananyaja-834815421407-python" \ ./day7_iam_least_privilege.sh ```

## Verification & Expected Output

- **Service Account Creation:** `day7-storage-reader@industrial-gist-325210.iam.gserviceaccount.com` is created without generating static JSON keys.
- **Impersonated Read (`ls`):** Lists objects inside `gs://ananyaja-834815421407-python` successfully.
- **Impersonated Write (`cp`):** Fails with `PERMISSION_DENIED` (`Permission 'storage.objects.create' denied`), confirming least-privilege isolation.
- **Automated Cleanup (`trap cleanup EXIT`):** Removes the bucket IAM policy binding and deletes the temporary service account even if an intermediate command fails.

## Troubleshooting & Notes

- **IAM Propagation Delay:** Newly created service accounts and `roles/iam.serviceAccountTokenCreator` bindings can take 15–30 seconds to propagate globally. If `iam.serviceAccounts.getAccessToken` fails immediately after creation, increase `sleep 10` to `sleep 25` in `day7_iam_least_privilege.sh` and re-run.
- **No Static Keys:** Using `--impersonate-service-account` mints short-lived OAuth tokens instead of downloading risky JSON key files.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.
