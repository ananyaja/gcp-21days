# GCP Day 2 — Segregated GCS Buckets for Python, SQL & HTML

**Project:** `834815421407`  
**Date:** November 28, 2026

## Bucket Layout
* `gs://ananyaja-834815421407-python`: `hello.py`, `run_sqlite_query.py`, `build_html_summary.py`
* `gs://ananyaja-834815421407-sql`: `check.sql`, `metrics.csv`, `summary_metrics.csv`
* `gs://ananyaja-834815421407-html`: `index.html`, `summary.html`

## Pipeline Flow
1. `run_sqlite_query.py` downloads `metrics.csv` from the SQL bucket, runs SQLite aggregation (`GROUP BY layer`), writes `summary_metrics.csv`, and uploads it back to the SQL bucket.
2. `build_html_summary.py` reads `summary_metrics.csv`, builds `summary.html`, and uploads it to the HTML bucket.

## Verification
```bash
gcloud storage ls gs://ananyaja-834815421407-python/ gs://ananyaja-834815421407-sql/ gs://ananyaja-834815421407-html/
python3 run_sqlite_query.py
python3 build_html_summary.py
```
