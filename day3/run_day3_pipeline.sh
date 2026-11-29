#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./run_day3_pipeline.sh --batch-date YYYY-MM-DD --python-bucket <bucket> --sql-bucket <bucket> --html-bucket <bucket>

Options:
  --batch-date     Batch date identifier (e.g., 2026-11-29)
  --python-bucket  GCS bucket for raw, staged, and quarantine CSVs
  --sql-bucket     GCS bucket for SQL summary CSVs
  --html-bucket    GCS bucket for rendered HTML reports
  -h, --help       Show this help message
EOF
}

BATCH_DATE=""
PYTHON_BUCKET=""
SQL_BUCKET=""
HTML_BUCKET=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --batch-date)
      BATCH_DATE="${2:-}"
      shift 2
      ;;
    --python-bucket)
      PYTHON_BUCKET="${2:-}"
      shift 2
      ;;
    --sql-bucket)
      SQL_BUCKET="${2:-}"
      shift 2
      ;;
    --html-bucket)
      HTML_BUCKET="${2:-}"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "ERROR: Unknown argument: $1" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ -z "$BATCH_DATE" || -z "$PYTHON_BUCKET" || -z "$SQL_BUCKET" || -z "$HTML_BUCKET" ]]; then
  echo "ERROR: --batch-date, --python-bucket, --sql-bucket, and --html-bucket are all required." >&2
  usage
  exit 1
fi

for cmd in python3 gcloud; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: $cmd is not installed or not on PATH." >&2
    exit 1
  fi
done

RAW_CSV="data/raw/orders_${BATCH_DATE}.csv"
VALID_CSV="data/staged/valid_orders_${BATCH_DATE}.csv"
REJECTED_CSV="data/quarantine/rejected_rows_${BATCH_DATE}.csv"
SUMMARY_CSV="data/summary/order_summary_${BATCH_DATE}.csv"
REPORT_HTML="data/html/order_report_${BATCH_DATE}.html"
DB_PATH="data/staging_${BATCH_DATE}.sqlite"

if [[ ! -f "$RAW_CSV" ]]; then
  echo "ERROR: Raw input file not found: $RAW_CSV" >&2
  exit 1
fi

mkdir -p "data/staged" "data/quarantine" "data/summary" "data/html"

echo "=== Stage 1: Explicit Validation ==="
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
python3 "${SCRIPT_DIR}/validate_batch.py" \
  --input-csv "$RAW_CSV" \
  --valid-out "$VALID_CSV" \
  --rejected-out "$REJECTED_CSV"

RAW_ROWS=$(( $(wc -l < "$RAW_CSV") - 1 ))
VALID_ROWS=$(( $(wc -l < "$VALID_CSV") - 1 ))
REJECTED_ROWS=$(( $(wc -l < "$REJECTED_CSV") - 1 ))
echo "Counts -> raw: ${RAW_ROWS}, valid: ${VALID_ROWS}, rejected: ${REJECTED_ROWS}"

echo "=== Stage 2: SQL Aggregation ==="
rm -f "$DB_PATH"
python3 - <<PY
import csv
import sqlite3

db_path = "${DB_PATH}"
valid_csv = "${VALID_CSV}"
summary_csv = "${SUMMARY_CSV}"

conn = sqlite3.connect(db_path)
cur = conn.cursor()

cur.execute("""
CREATE TABLE valid_orders (
    order_id TEXT PRIMARY KEY,
    amount REAL NOT NULL,
    quantity INTEGER NOT NULL
)
""")

with open(valid_csv, "r", newline="", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    rows = [
        (r["order_id"].strip(), float(r["amount"]), int(r["quantity"]))
        for r in reader
    ]

if rows:
    cur.executemany(
        "INSERT INTO valid_orders (order_id, amount, quantity) VALUES (?, ?, ?)",
        rows,
    )
conn.commit()

cur.execute("""
SELECT
    '${BATCH_DATE}' AS batch_date,
    COUNT(*) AS valid_order_count,
    COALESCE(SUM(quantity), 0) AS total_units,
    ROUND(COALESCE(SUM(amount), 0.0), 2) AS gross_amount,
    ROUND(COALESCE(AVG(amount), 0.0), 2) AS avg_order_amount
FROM valid_orders
""")
headers = [col[0] for col in cur.description]
summary_row = cur.fetchone()

with open(summary_csv, "w", newline="", encoding="utf-8") as out:
    writer = csv.writer(out)
    writer.writerow(headers)
    writer.writerow(summary_row)

conn.close()
print("SQL summary written ->", summary_csv)
PY

echo "=== Stage 3: Generate HTML Report ==="
python3 - <<PY
import csv
import html

summary_csv = "${SUMMARY_CSV}"
rejected_csv = "${REJECTED_CSV}"
report_html = "${REPORT_HTML}"

with open(summary_csv, "r", newline="", encoding="utf-8") as f:
    summary_rows = list(csv.DictReader(f))

with open(rejected_csv, "r", newline="", encoding="utf-8") as f:
    rejected_rows = list(csv.DictReader(f))

s = summary_rows[0]
rej_html_rows = "\n".join(
    f"<tr><td>{html.escape(r.get('order_id', ''))}</td>"
    f"<td>{html.escape(r.get('amount', ''))}</td>"
    f"<td>{html.escape(r.get('quantity', ''))}</td>"
    f"<td>{html.escape(r.get('rejection_reason', ''))}</td></tr>"
    for r in rejected_rows
)

doc = f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <title>Order Batch Report - {html.escape(s['batch_date'])}</title>
  <style>
    body {{ font-family: sans-serif; margin: 2rem; color: #222; }}
    table {{ border-collapse: collapse; width: 100%; margin-bottom: 1.5rem; }}
    th, td {{ border: 1px solid #ccc; padding: 8px 10px; text-align: left; }}
    th {{ background: #f4f6f8; }}
  </style>
</head>
<body>
  <h1>Batch Summary: {html.escape(s['batch_date'])}</h1>
  <table>
    <tr>
      <th>Valid Orders</th>
      <th>Total Units</th>
      <th>Gross Amount</th>
      <th>Avg Order Amount</th>
      <th>Quarantined Rows</th>
    </tr>
    <tr>
      <td>{html.escape(s['valid_order_count'])}</td>
      <td>{html.escape(s['total_units'])}</td>
      <td>{html.escape(s['gross_amount'])}</td>
      <td>{html.escape(s['avg_order_amount'])}</td>
      <td>{len(rejected_rows)}</td>
    </tr>
  </table>
  <h2>Quarantined Records</h2>
  <table>
    <tr><th>order_id</th><th>amount</th><th>quantity</th><th>rejection_reason</th></tr>
    {rej_html_rows}
  </table>
</body>
</html>
"""

with open(report_html, "w", encoding="utf-8") as out:
    out.write(doc)

print("HTML report written ->", report_html)
PY

echo "=== Stage 4: Upload Artifacts to Segregated GCS Buckets ==="
PY_PREFIX="gs://${PYTHON_BUCKET}/day3/batch_date=${BATCH_DATE}"
SQL_PREFIX="gs://${SQL_BUCKET}/day3/batch_date=${BATCH_DATE}"
HTML_PREFIX="gs://${HTML_BUCKET}/day3/batch_date=${BATCH_DATE}"

gcloud storage cp "$RAW_CSV" "${PY_PREFIX}/raw/"
gcloud storage cp "$VALID_CSV" "${PY_PREFIX}/staged/"
gcloud storage cp "$REJECTED_CSV" "${PY_PREFIX}/quarantine/"
gcloud storage cp "$SUMMARY_CSV" "${SQL_PREFIX}/summary/"
gcloud storage cp "$REPORT_HTML" "${HTML_PREFIX}/report/"

echo "=== Stage 5: Verify Uploaded Objects Across Buckets ==="
gcloud storage ls "${PY_PREFIX}/**" "${SQL_PREFIX}/**" "${HTML_PREFIX}/**"
echo "Day 3 multi-bucket pipeline completed successfully for ${BATCH_DATE}."
