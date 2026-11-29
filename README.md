# ☁️ Day 1: GCP Setup & Instant Static Hosting (Always Free Tier)
![Google Cloud](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![GNU Bash](https://img.shields.io/badge/GNU_Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)
![Free Tier](https://img.shields.io/badge/GCP_Tier-Always_Free-0F9D58?style=for-the-badge)

A lightweight, practical log of getting started with Google Cloud Platform (GCP), setting up cost guardrails, and deploying a live static webpage using **Cloud Shell** and **Cloud Storage**.

---

## 🎯 Goal
Verify the active GCP project and IAM permissions, configure a monthly billing alert, and host a live `index.html` webpage using `gcloud` CLI commands inside the Always Free tier.

---

## 🛡️ Guardrails & Free-Tier Rules
* **Active Project Check:** Always confirm the active `PROJECT_ID` in both the Console top bar and Cloud Shell prompt before running commands.
* **IAM Principle:** Understand `Principal + Role + Resource` and avoid assigning broad `Owner` roles to service accounts.
* **Billing Safety:** Set an email budget alert early (`Alerts only` covers all services, unlike `Spend cap enforcement` which covers only limited services).
* **Always Free Storage Rules:**
  * Storage class must be **Standard** (Nearline, Coldline, and Archive are not Always Free).
  * Location type must be a single **Region** in `us-central1`, `us-west1`, or `us-east1` (avoid Multi-region or Dual-region).

---

## 🛠️ Step-by-Step Commands (Cloud Shell)

### 1. Verify Active Account & Project
```bash
gcloud auth list
gcloud config list
```

### 2. Create an Always Free Cloud Storage Bucket
Replace `<YOUR_UNIQUE_BUCKET_NAME>` with a globally unique lowercase name:
```bash
gcloud storage buckets create gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --location=us-central1 \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access
```

### 3. Allow Public Read Access for Static Files
```bash
gcloud storage buckets add-iam-policy-binding gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --member=allUsers \
  --role=roles/storage.objectViewer
```

### 4. Configure Default Index & Error Pages
```bash
gcloud storage buckets update gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --web-main-page-suffix=index.html \
  --web-error-page=404.html
```

### 5. Deploy & Test a Live Webpage
```bash
echo "<h1>Day 1 GCP Static Hosting Live</h1>" > index.html
gcloud storage cp index.html gs://<YOUR_UNIQUE_BUCKET_NAME>/
```

Open in browser:
```text
https://storage.googleapis.com/<YOUR_UNIQUE_BUCKET_NAME>/index.html
```

---

## 💡 Day 1 Takeaways
* **Zero-wait deployment:** Uploading via `gcloud storage cp` makes static files live immediately with no server setup.
* **Console + CLI parity:** Everything created in Cloud Shell appears immediately under **Cloud Storage → Buckets** in the GCP Console.
* **Keep it simple:** Text-first Markdown notes without heavy screenshots stay fast to write, easy to search, and effortless to reuse.

## Day 3 — Explicit Validation, Quarantine & Multi-Bucket Pipeline
- **`validate_batch.py`**: Validates required columns, non-null fields, and numeric bounds via `argparse` CLI flags, routing invalid rows to `rejected_rows` with explicit `rejection_reason` tags.
- **`run_day3_pipeline.sh`**: Orchestrates validation, SQLite SQL aggregation, HTML summary report generation, and partitioned uploads (`batch_date=YYYY-MM-DD`) across dedicated Python, SQL, and HTML Cloud Storage buckets.
