#!/usr/bin/env bash
set -euo pipefail

BUCKET="gs://ananyaja-834815421407-python"

# Upload and list objects
gcloud storage cp python/csv_to_markdown.py "$BUCKET/"
gcloud storage ls -l "$BUCKET/"

# Implicit prefix copy, rename (mv), and cleanup (rm)
gcloud storage cp "$BUCKET/csv_to_markdown.py" "$BUCKET/backup/csv_to_markdown.py"
gcloud storage mv "$BUCKET/backup/csv_to_markdown.py" "$BUCKET/backup/csv_to_md_v1.py"
gcloud storage rm "$BUCKET/backup/csv_to_md_v1.py"

# Inspect and update object metadata
gcloud storage objects describe "$BUCKET/csv_to_markdown.py"
gcloud storage objects update "$BUCKET/csv_to_markdown.py" --update-custom-metadata=stage=day4
gcloud storage objects update "$BUCKET/csv_to_markdown.py" --remove-custom-metadata=stage
