# GCP Day 2 — Segregated GCS Buckets for Python, SQL & HTML
![Google Cloud](https://img.shields.io/badge/Google_Cloud-4285F4?style=for-the-badge&logo=google-cloud&logoColor=white)
![GNU Bash](https://img.shields.io/badge/GNU_Bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)
![Debian](https://img.shields.io/badge/Debian-A81D33?style=for-the-badge&logo=debian&logoColor=white)
![Free Tier](https://img.shields.io/badge/GCP_Tier-Always_Free-0F9D58?style=for-the-badge)

**Environment:** Google Cloud Shell (`us-central1` Always Free storage posture)

## Bucket Architecture & Access Posture

| Bucket | Role | Access / Metadata | Stored Artifacts |
| :--- | :--- | :--- | :--- |
| `gs://<username>-<project_id>-python` | Python scripts & automation | Uniform bucket-level access; public access prevention enforced | `hello.py`, `run_sqlite_query.py`, `build_html_summary.py` |
| `gs://<username>-<project_id>-sql` | Raw inputs, SQL & aggregated CSVs | Uniform bucket-level access; public access prevention enforced | `check.sql`, `metrics.csv`, `summary_metrics.csv` |
| `gs://<username>-<project_id>-html` | Rendered HTML outputs & web pages | Separate web layer (`text/html; charset=utf-8` on rendered HTML) | `index.html`, `summary.html` |

## End-to-End Pipeline Flow

1. **Ingest & Query (`run_sqlite_query.py`):**
   - Downloads `metrics.csv` from `gs://<username>-<project_id>-sql/metrics.csv` using `google-cloud-storage`.
   - Loads records into an in-memory SQLite database (`layer_metrics`) and runs a `GROUP BY layer` aggregation with `COUNT(*)` and `ROUND(AVG(score), 2)`.
   - Writes `summary_metrics.csv` locally and uploads it back to `gs://<username>-<project_id>-sql/summary_metrics.csv`.
   - Stored in `gs://<username>-<project_id>-python/run_sqlite_query.py`.

2. **Render HTML Summary (`build_html_summary.py`):**
   - Downloads `summary_metrics.csv` from `gs://<username>-<project_id>-sql/summary_metrics.csv`.
   - Escapes table cells with `html.escape(...)` and builds `summary.html`.
   - Uploads `summary.html` with `content_type="text/html; charset=utf-8"` to `gs://<username>-<project_id>-html/summary.html`.
   - Stored in `gs://<username>-<project_id>-python/build_html_summary.py`.

## Verification

```bash
gcloud storage ls gs://<username>-<project_id>-python/ gs://<username>-<project_id>-sql/ gs://<username>-<project_id>-html/
python3 run_sqlite_query.py
python3 build_html_summary.py
```

## ✅ Verification Checklist
* [x] Inspected and ran SQLite query logic (run_sqlite_query.py)

* [x] Generated HTML summary output (build_html_summary.py)

* [x] Verified artifacts and bucket uploads cleanly

* [x] No credentials, keys, or sensitive data stored in the repository

## 💡 Key Takeaways
* Structured Local Data First: Running clean SQLite queries and HTML summary scripts locally makes cloud staging and verification predictable.

* Keep Scripts & Outputs Traceable: Pairing query scripts with summary generators establishes a clear path from local data to cloud storage.

## License

Copyright (c) 2026 Ananyaja Debadipta — Released under the [MIT License](./LICENSE). 

Formatted and reviewed with assistance from Gemini.
