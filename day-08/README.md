# Day 8: CLI Data Processing & Google Cloud Storage (GCS) Basics

![Sprint Day](https://img.shields.io/badge/Sprint-Day_08_%2F_21-4285F4?style=flat-square&logo=googlecloud&logoColor=white)
![GCP](https://img.shields.io/badge/Google_Cloud-Cloud_Storage-4285F4?style=flat-square&logo=googlecloud&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-CSV_Pipelines-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-blue?style=flat-square)

## Overview

Today's lab focused on two foundational data engineering skills in Google Cloud Shell:

1. **Inspecting, filtering, and summarizing CSV data** directly from the Linux command line without writing scripts.
2. **Creating a Google Cloud Storage (GCS) bucket**, uploading raw data, and streaming cloud objects straight into Linux pipelines.

## Sample Dataset (`sample_orders.csv`)

Created locally in Cloud Shell to practice command-line transformations and cloud uploads:

```
order_id,product,region,amount_inr,status
1001,Notebook,East,250,completed
1002,Pen Set,South,180,completed
1003,Desk Lamp,East,1250,pending
1004,Notebook,West,250,cancelled
1005,USB Hub,South,890,completed
1006,Desk Lamp,North,1250,completed
1007,Pen Set,East,180,pending
1008,USB Hub,West,890,completed
```

## Commands Practiced

### 1. Local CSV Inspection & Aggregation

- **Preview & Line Count:** ``` head -n 5 sample_orders.csv wc -l sample_orders.csv ```
- **Case-Insensitive, Whole-Word Filtering (`grep`):** ``` grep -iw "completed" sample_orders.csv | wc -l ```
- **Column Extraction (`cut`) & Chaining:** ``` cut -d ',' -f 2,5 sample_orders.csv grep -iw "pending" sample_orders.csv | cut -d ',' -f 2 ```
- **Skip Header, Group, Count & Rank (`tail`, `sort`, `uniq`):** ``` tail -n +2 sample_orders.csv | cut -d ',' -f 3 | sort | uniq -c | sort -nr ```

### 2. Google Cloud Storage (`gcloud storage`)

- **Create a Bucket in Mumbai (`asia-south1`):** ``` export BUCKET_NAME="gs://$(gcloud config get-value project)-day8-orders" gcloud storage buckets create $BUCKET_NAME --location=asia-south1 ```
- **Upload & Verify Object:** ``` gcloud storage cp sample_orders.csv $BUCKET_NAME/raw/ gcloud storage ls -l $BUCKET_NAME/raw/ ```
- **Stream Directly from GCS into a Linux Pipeline:** ``` gcloud storage cat $BUCKET_NAME/raw/sample_orders.csv | grep -iw "completed" ```
- **Cleanup Practice Resources:** ``` gcloud storage rm --recursive $BUCKET_NAME ```

## Key Takeaways

- **Filter before cutting:** Always run `grep` before `cut` in a pipeline so you do not strip out columns needed for filtering.
- **Sort before `uniq`:** `uniq` only collapses adjacent duplicate lines, so always sort first.
- **Bucket locations are immutable:** `asia-south1` (Mumbai) keeps data in India with low latency for Indian users, though Google Cloud's 5 GB Always Free storage tier applies only to `us-east1`, `us-west1`, and `us-central1`.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE).

*Formatted and reviewed with assistance from Gemini.*
