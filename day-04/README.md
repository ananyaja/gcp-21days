# Day 04: Object Metadata, `rsync` Synchronization & Soft-Delete Recovery

![GCP](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/Cloud_Storage-GCS-34A853?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Shell](https://img.shields.io/badge/Cloud_Shell-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen?style=for-the-badge)
![Sprint](https://img.shields.io/badge/Sprint-Day_04_of_21_(Merged_4%2B5)-blue?style=for-the-badge)

> **Focus:** Managing object-level metadata, synchronizing local workspaces with Google Cloud Storage (GCS) using `gcloud storage rsync`, and recovering accidentally deleted objects via Soft Delete.

## Learning Objectives
- Attach, inspect, and update **custom metadata** on GCS objects.
- Synchronize local files with segregated GCS buckets (`python`, `sql`, `html`) using `gcloud storage rsync`.
- Recover deleted objects using **Soft Delete**.

## Verification Checklist
- [x] Custom metadata applied and verified
- [x] `gcloud storage rsync` tested safely
- [x] Soft-delete recovery verified
