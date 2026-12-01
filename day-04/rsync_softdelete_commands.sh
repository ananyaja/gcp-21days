#!/usr/bin/env bash
set -euo pipefail

BUCKET="gs://ananyaja-834815421407-python"
LOCAL_DIR="/tmp/gcs_sync_demo"

# 1. Verify file integrity between GCS and local disk
gcloud storage cp "$BUCKET/csv_to_markdown.py" /tmp/downloaded_csv_to_markdown.py
diff -s ~/markdown-conversion-utilities/python/csv_to_markdown.py /tmp/downloaded_csv_to_markdown.py
gcloud storage hash ~/markdown-conversion-utilities/python/csv_to_markdown.py

# 2. Sync local folder to a GCS prefix and preview unmatched deletions
mkdir -p "$LOCAL_DIR"
cp ~/markdown-conversion-utilities/python/csv_to_markdown.py "$LOCAL_DIR/"
echo "# day5 test note" > "$LOCAL_DIR/notes.md"
gcloud storage rsync "$LOCAL_DIR" "$BUCKET/sync-demo/"

rm "$LOCAL_DIR/notes.md"
gcloud storage rsync --dry-run --delete-unmatched-destination-objects "$LOCAL_DIR" "$BUCKET/sync-demo/"
gcloud storage rsync --delete-unmatched-destination-objects "$LOCAL_DIR" "$BUCKET/sync-demo/"

# 3. Inspect soft-delete policy, list soft-deleted objects, and restore
gcloud storage buckets describe "$BUCKET" --format="yaml(name,soft_delete_policy)"
gcloud storage ls "$BUCKET/**" --soft-deleted
# Restore syntax (replace <GENERATION> with the ID from --soft-deleted output):
# gcloud storage restore "$BUCKET/sync-demo/notes.md#<GENERATION>"
