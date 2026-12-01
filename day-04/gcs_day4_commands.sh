#!/usr/bin/env bash
set -euo pipefail

PYTHON_BUCKET="gs://ananyaja-834815421407-python"
SQL_BUCKET="gs://ananyaja-834815421407-sql"
HTML_BUCKET="gs://ananyaja-834815421407-html"

echo "Listing segregated GCS buckets..."
for b in "$PYTHON_BUCKET" "$SQL_BUCKET" "$HTML_BUCKET"; do
  echo "=== $b ==="
  gcloud storage ls "$b" || true
done

echo "Checking soft-deleted objects in $PYTHON_BUCKET..."
gcloud storage ls --soft-deleted "$PYTHON_BUCKET/" || true
