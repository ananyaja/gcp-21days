
# ☁️ GCP 21-Day Sprint (`gcp-21days`)

![GCP](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/Cloud_Storage-GCS-34A853?style=for-the-badge&logo=google-cloud&logoColor=white)
![BigQuery](https://img.shields.io/badge/Analytics-BigQuery-669DF6?style=for-the-badge&logo=google-bigquery&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Bash](https://img.shields.io/badge/Shell_Script-Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Status](https://img.shields.io/badge/Sprint-In_Progress-yellow?style=for-the-badge)

> **Focus:** A self-paced, 21-day hands-on Google Cloud Platform (GCP) engineering log built in **Cloud Shell**—moving from Cloud Storage basics and defensive CLI automation to BigQuery, Compute/Cloud Run, and reproducible data workflows.

---

## ✨ Key Features
- **Segregated Cloud Storage Architecture:** Separates Python scripts (`-python`), SQL/SQLite datasets (`-sql`), and static web artifacts (`-html`) across dedicated GCS buckets.
- **Defensive CLI & Python Automation:** Wraps `gcloud` operations in error-safe Bash scripts (`set -euo pipefail`) and validation pipelines with quarantine logging.
- **Cost & Security Guardrails:** Enforces Always Free region/storage-class rules, IAM least-privilege checks, and strict repository hygiene (no credentials or `.env` files committed).
- **Reproducible Daily Logs:** Each day (`day-01` to `day-21`) maintains self-contained commands, runnable scripts, verification checklists, and key takeaways.

---

## 📁 Repository Structure

```text
gcp-21days/
├── LICENSE
├── README.md
├── day-01/
│   └── README.md
├── day-02/
│   ├── README.md
│   ├── build_html_summary.py
│   └── run_sqlite_query.py
├── day-03/
│   ├── README.md
│   ├── run_day3_pipeline.sh
│   └── validate_batch.py
├── day-04/
│   ├── README.md
│   ├── gcs_day4_commands.sh
│   └── rsync_softdelete_commands.sh
└── day-05/
    ├── README.md
    └── batch_bucket_audit.sh
```

## 🌐 How `gcp-21days` Connects to Future Custom Domains & Apps

| What You Are Learning in gcp-21days | How It Powers Your Custom Domain Later                                                                                                            |
| :---------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------ |
| Cloud Storage Buckets               | Hosts static HTML/JS tools and simulation pages directly from a bucket (`c.storage.googleapis.com`) or behind a Load Balancer with automatic HTTPS. |
| Cloud Run / Compute                 | Runs Python backends or interactive apps and maps directly to a custom subdomain (e.g., `app.yourdomain.com`).                                    |
| IAM & Service Accounts              | Keeps your buckets and scripts secure with least-privilege access before anything goes public.                                                    |
| Cloud Shell & gcloud CLI            | Lets you deploy updates and manage domain mappings cleanly from the terminal without clicking through dozens of menus.                            |

---

## 🗺️ 21-Day Sprint Roadmap

| Phase                                    | Days                      | Focus Area                             | Core Hands-On Deliverables                                                                              |
| ---------------------------------------- | ------------------------- | -------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| Phase 1: Cloud Shell & Storage Basics    | Day 1                     | Cloud Shell & GCS Setup                | Configure project, inspect environment, <br>create segregated GCS buckets (python, sql, html).              |
|                                          | Day 2                     | Python & SQLite Cloud Uploads          | Upload Python scripts and SQLite database artifacts <br>via gcloud storage and verify object paths.         |
|                                          | Day 3                     | Static Web & HTML Artifacts            | Upload HTML/JS/CSS files, inspect content types, <br>and verify browser/object accessibility.               |
|                                          | Day 4 (Merged Days 4 & 5) | Metadata, Sync & Soft-Delete Recovery  | Set/read custom object metadata, run gcloud storage rsync, <br>test deletions, and restore via soft-delete. |
| Phase 2: Querying, CLI & Automation      | Day 5                     | IAM & Access Hygiene                   | Inspect IAM roles, least-privilege concepts, <br>and bucket-level access controls safely.                   |
|                                          | Day 6                     | CLI Scripting & Batch Operations       | Write shell/Python automation scripts wrapping <br>gcloud storage commands with error checks.               |
|                                          | Day 7                     | Structured Data & SQLite-to-Cloud      | Normalize local SQLite/CSV datasets and <br>stage structured outputs cleanly in GCS.                        |
|                                          | Day 8                     | BigQuery Fundamentals                  | Create a dataset and table, load CSV/JSON from GCS, <br>and run SQL analytical queries.                     |
|                                          | Day 9                     | BigQuery Transformations & Views       | Write SQL aggregations, CTEs, and views; <br>export query results back to GCS.                              |
|                                          | Day 10                    | Phase 1–2 Checkpoint & Audit           | Audit bucket contents, cost/quota awareness, <br>and document Phase 1–2 lessons.                            |
| Phase 3: Compute, Containers & APIs      | Day 11                    | Compute Engine Basics                  | Provision a small VM instance, SSH in via Cloud Shell, <br>inspect system specs, and clean up.              |
|                                          | Day 12                    | Startup Scripts & Web Serving          | Launch a lightweight HTTP/<br>Python service on a VM and test connectivity.                                 |
|                                          | Day 13                    | Serverless Functions / Cloud Run Intro | Deploy a simple Python/Flask or HTTP endpoint <br>and verify logs.                                          |
|                                          | Day 14                    | Environment Variables & Configs        | Separate configuration from code <br>and test repeatable deployments.                                       |
|                                          | Day 15                    | Pipeline Integration                   | Connect a data processing script or SQL workflow <br>with cloud storage/query outputs.                      |
| Phase 4: Data Preprocessing, ML & Polish | Day 16                    | Data Preprocessing in Cloud            | Run pandas/numpy cleaning and validation workflows <br>on staged datasets.                                  |
|                                          | Day 17                    | Exploratory Data Analysis (EDA)        | Generate summary metrics and visual artifacts <br>from processed datasets.                                  |
|                                          | Day 18                    | Baseline Modeling / Math Check         | Test a clean statistical or ML baseline <br>and log evaluation metrics.                                     |
|                                          | Day 19                    | Documentation & Reproducibility        | Structure scripts, sample inputs/outputs, <br>and clear run commands.                                       |
|                                          | Day 20                    | End-to-End Dry Run                     | Execute the full workflow from raw input <br>to final output from scratch.                                  |
| Phase 5: Capstone & Review               | Day 21                    | Capstone Summary & Resource Cleanup    | Finalize project notes, verify no unintended <br>running instances remain, and plan next steps.             |

Formatted and reviewed with assistance from Gemini.
