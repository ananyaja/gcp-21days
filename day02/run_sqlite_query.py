import csv
import sqlite3
from google.cloud import storage

PROJECT_ID = "834815421407"
SOURCE_BUCKET = "ananyaja-834815421407-sql"
SOURCE_BLOB = "metrics.csv"
LOCAL_INPUT_CSV = "metrics_local.csv"

OUTPUT_CSV = "summary_metrics.csv"
DEST_BUCKET = "ananyaja-834815421407-sql"
DEST_BLOB = "summary_metrics.csv"

# 1. Download source CSV from GCS
client = storage.Client(project=PROJECT_ID)
source_bucket = client.bucket(SOURCE_BUCKET)
source_bucket.blob(SOURCE_BLOB).download_to_filename(LOCAL_INPUT_CSV)

# 2. Load into SQLite and run aggregation query
conn = sqlite3.connect(":memory:")
cur = conn.cursor()
cur.execute(
    """
    CREATE TABLE layer_metrics (
        day INTEGER,
        layer TEXT,
        score REAL
    )
    """
)

with open(LOCAL_INPUT_CSV, newline="", encoding="utf-8") as f:
    rows = [
        (int(r["day"]), r["layer"], float(r["score"]))
        for r in csv.DictReader(f)
    ]

cur.executemany(
    "INSERT INTO layer_metrics (day, layer, score) VALUES (?, ?, ?)",
    rows,
)
conn.commit()

query = """
SELECT
    layer,
    COUNT(*) AS entries,
    ROUND(AVG(score), 2) AS avg_score
FROM layer_metrics
GROUP BY layer
ORDER BY avg_score DESC
"""

results = cur.execute(query).fetchall()
conn.close()

# 3. Write SQLite query results to a local CSV file
with open(OUTPUT_CSV, "w", newline="", encoding="utf-8") as out_f:
    writer = csv.writer(out_f)
    writer.writerow(["layer", "entries", "avg_score"])
    writer.writerows(results)

# 4. Upload the output CSV back to GCS
dest_bucket = client.bucket(DEST_BUCKET)
dest_bucket.blob(DEST_BLOB).upload_from_filename(OUTPUT_CSV)

print(f"Saved {OUTPUT_CSV} and uploaded to gs://{DEST_BUCKET}/{DEST_BLOB}")
