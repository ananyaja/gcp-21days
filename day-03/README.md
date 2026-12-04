# Day 3 — Explicit Validation, Quarantine & Multi-Bucket GCS Pipeline

![Sprint](https://img.shields.io/badge/GCP%2021--Days-Day%203-4285F4?logo=googlecloud&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![Shell](https://img.shields.io/badge/Bash-set%20--euo%20pipefail-4EAA25?logo=gnubash&logoColor=white)
![SQLite](https://img.shields.io/badge/SQL-SQLite3-003B57?logo=sqlite&logoColor=white)
![Status](https://img.shields.io/badge/Pipeline-Verified-success)

A deterministic, single-command batch pipeline that enforces explicit input validation, quarantines invalid records with diagnostic reasons, computes SQL aggregations, renders an HTML report, and routes artifacts across segregated Google Cloud Storage (GCS) buckets.

---

## Pipeline Stages

1. **Stage 1 — Explicit Validation (`validate_batch.py`):** Checks required headers, non-null fields, numeric types, and lower bounds. Valid records go to `data/staged/`, while invalid records go to `data/quarantine/` with a `rejection_reason` column.
2. **Stage 2 — SQL Aggregation (`sqlite3`):** Loads staged valid orders into an ephemeral SQLite table and computes batch-level metrics (`valid_order_count`, `total_units`, `gross_amount`, `avg_order_amount`).
3. **Stage 3 — HTML Reporting:** Renders a self-contained HTML summary combining the SQL metrics table and quarantined records table.
4. **Stage 4 — Segregated GCS Uploads:** Uploads artifacts into `batch_date=YYYY-MM-DD` partitions across dedicated Python, SQL, and HTML buckets.
5. **Stage 5 — Post-Upload Verification:** Lists all remote objects with `gcloud storage ls` to confirm delivery.

---

## Explicit Validation Rules (`validate_batch.py`)

| Column | Required | Type | Constraint | `rejection_reason` Tag |
| :--- | :--- | :--- | :--- | :--- |
| `order_id` | Yes | `str` | Non-empty after `.strip()` | `missing_order_id` |
| `amount` | Yes | `float` | `amount >= 0.0` | `missing_amount`, `invalid_amount_type`, `amount_below_min` |
| `quantity` | Yes | `int` | `quantity >= 1` | `missing_quantity`, `invalid_quantity_type`, `quantity_below_min` |

Multiple rule failures on the same row are joined with `;` (e.g., `missing_order_id;amount_below_min`).

---

## GCS Bucket & Prefix Layout

| Artifact | Local Path | Target GCS Destination |
| :--- | :--- | :--- |
| Raw input CSV | `data/raw/orders_<DATE>.csv` | `gs://<PYTHON_BUCKET>/day3/batch_date=<DATE>/raw/` |
| Valid staged CSV | `data/staged/valid_orders_<DATE>.csv` | `gs://<PYTHON_BUCKET>/day3/batch_date=<DATE>/staged/` |
| Quarantined CSV | `data/quarantine/rejected_rows_<DATE>.csv` | `gs://<PYTHON_BUCKET>/day3/batch_date=<DATE>/quarantine/` |
| SQL summary CSV | `data/summary/order_summary_<DATE>.csv` | `gs://<SQL_BUCKET>/day3/batch_date=<DATE>/summary/` |
| HTML batch report | `data/html/order_report_<DATE>.html` | `gs://<HTML_BUCKET>/day3/batch_date=<DATE>/report/` |

---

## Usage

### 1. Run Standalone Validation

```bash
python3 day3/validate_batch.py \
  --input-csv data/raw/orders_2026-11-29.csv \
  --valid-out data/staged/valid_orders_2026-11-29.csv \
  --rejected-out data/quarantine/rejected_rows_2026-11-29.csv

---

## ✅ Verification Checklist
- [x] Validated batch inputs/outputs (`validate_batch.py`)
- [x] Executed pipeline workflow (`run_day3_pipeline.sh`)
- [x] Verified static/web or artifact outputs cleanly
- [x] No credentials, keys, or sensitive data stored in the repository

## 💡 Key Takeaways
- **Validate Before Running Pipelines:** Checking batch data with a validation script catches bad inputs before pipeline steps run.
- **Automate Repeatable Steps:** Wrapping multi-step CLI/script runs into a shell script saves time and reduces manual typos.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.
