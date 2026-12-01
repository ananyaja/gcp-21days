#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="${1:-$(gcloud config get-value project 2>/dev/null)}"
if [[ -z "${PROJECT_ID}" || "${PROJECT_ID}" == "(unset)" ]]; then
  echo "Error: No active GCP project set." >&2
  exit 1
fi

BUCKETS=(
  "gs://ananyaja-834815421407-python"
  "gs://ananyaja-834815421407-sql"
  "gs://ananyaja-834815421407-html"
)

echo "Project: ${PROJECT_ID}"
echo "----------------------------------------"

for bucket in "${BUCKETS[@]}"; do
  echo "Checking ${bucket}..."
  if gcloud storage ls "${bucket}" >/dev/null 2>&1; then
    count=$(gcloud storage ls "${bucket}" 2>/dev/null | wc -l | tr -d ' ')
    echo "  Status: Reachable | Top-level items: ${count}"
  else
    echo "  Status: Not accessible or missing" >&2
  fi
done
