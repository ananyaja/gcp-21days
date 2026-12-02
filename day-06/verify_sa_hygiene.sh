#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="${1:-$(gcloud config get-value project 2>/dev/null)}"

if [[ -z "$PROJECT_ID" ]]; then
  echo "Error: No GCP project configured." >&2
  exit 1
fi

echo "=== Service Account & Key Hygiene Audit ($PROJECT_ID) ==="
printf "%-55s %-15s\n" "SERVICE ACCOUNT" "USER-MANAGED KEYS"
printf "%-55s %-15s\n" "---------------" "-----------------"

while IFS= read -r sa_email; do
  [[ -z "$sa_email" ]] && continue
  key_count=$(gcloud iam service-accounts keys list \
    --iam-account="$sa_email" \
    --managed-by=user \
    --format="value(name)" 2>/dev/null | wc -l | tr -d ' ')
  printf "%-55s %-15s\n" "$sa_email" "$key_count"
done < <(gcloud iam service-accounts list --project="$PROJECT_ID" --format="value(email)")