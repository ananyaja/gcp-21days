import csv, html
from google.cloud import storage

PROJECT_ID = "834815421407"
SQL_BUCKET = "ananyaja-834815421407-sql"
HTML_BUCKET = "ananyaja-834815421407-html"
CSV_BLOB = "summary_metrics.csv"
LOCAL_CSV = "summary_metrics.csv"
LOCAL_HTML = "summary.html"

client = storage.Client(project=PROJECT_ID)
client.bucket(SQL_BUCKET).blob(CSV_BLOB).download_to_filename(LOCAL_CSV)

with open(LOCAL_CSV, newline="", encoding="utf-8") as f:
    rows = list(csv.DictReader(f))

table_rows = "\n".join(
    f"<tr><td>{html.escape(r['layer'])}</td><td>{html.escape(r['entries'])}</td><td>{html.escape(r['avg_score'])}</td></tr>"
    for r in rows
)

page = f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>GCS Layer Summary</title>
  <style>
    body {{ font-family: sans-serif; max-width: 600px; margin: 2rem auto; }}
    table {{ border-collapse: collapse; width: 100%; }}
    th, td {{ border: 1px solid #ccc; padding: 8px 12px; text-align: left; }}
    th {{ background: #f4f4f4; }}
  </style>
</head>
<body>
  <h2>GCS Layer Summary</h2>
  <table>
    <thead><tr><th>Layer</th><th>Entries</th><th>Avg Score</th></tr></thead>
    <tbody>
{table_rows}
    </tbody>
  </table>
</body>
</html>
"""

with open(LOCAL_HTML, "w", encoding="utf-8") as out:
    out.write(page)

blob = client.bucket(HTML_BUCKET).blob(LOCAL_HTML)
blob.upload_from_filename(LOCAL_HTML, content_type="text/html; charset=utf-8")
print("Uploaded", LOCAL_HTML, "to", HTML_BUCKET)
