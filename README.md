# GCP 21 Days

![Google Cloud](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![GNU Bash](https://img.shields.io/badge/GNU_Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)
![Free Tier](https://img.shields.io/badge/GCP_Tier-Always_Free-0F9D58?style=for-the-badge)

Simple, small, hands-on daily notes for learning Google Cloud Platform (GCP) from scratch—starting with free-tier static website hosting via Cloud Shell.

---

## Day 1: Free-Tier Static Hosting on Cloud Storage

### Goal
Set up a GCP project safely and host a live `index.html` page on Cloud Storage at ₹0 cost.

### Free-Tier & Billing Guardrails
* **Billing Alert:** Created a ₹100 monthly email alert (`50%`, `90%`, `100%`) under **Billing → Budgets & alerts** so there are no surprise charges.
* **Always Free Region:** Used `us-central1` (eligible US regions: `us-central1`, `us-west1`, `us-east1`) with **Standard** storage class (5 GB Always Free cap).

### Commands Used (Cloud Shell)

```bash
# 1. Verify active account and project
gcloud auth list
gcloud config list

# 2. Create a public-ready Always Free bucket
gcloud storage buckets create gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --location=us-central1 \
  --default-storage-class=STANDARD \
  --uniform-bucket-level-access

# 3. Allow public read access for website visitors
gcloud storage buckets add-iam-policy-binding gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --member=allUsers \
  --role=roles/storage.objectViewer

# 4. Set default index and 404 pages
gcloud storage buckets update gs://<YOUR_UNIQUE_BUCKET_NAME> \
  --web-main-page-suffix=index.html \
  --web-error-page=404.html

# 5. Create and upload a test page
echo "<h1>Day 1 GCP Static Hosting Live</h1>" > index.html
gcloud storage cp index.html gs://<YOUR_UNIQUE_BUCKET_NAME>/
