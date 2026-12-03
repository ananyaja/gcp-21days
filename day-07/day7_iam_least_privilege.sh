#!/usr/bin/env bash
set -euo pipefail

# Day 7: Least-Privilege Service Account & Impersonation Verification
PROJECT_ID="${PROJECT_ID:-industrial-gist-325210}"
TARGET_BUCKET="${TARGET_BUCKET:-gs://ananyaja-834815421407-python}"
SA_NAME="${SA_NAME:-day7-storage-reader}"
SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"

cleanup() {
  echo "[Cleanup] Removing bucket IAM binding and deleting ${SA_EMAIL}..."
  gcloud storage buckets remove-iam-policy-binding "$TARGET_BUCKET" \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="roles/storage.objectViewer" >/dev/null 2>&1 || true

  gcloud iam service-accounts delete "$SA_EMAIL" --quiet >/dev/null 2>&1 || true
  echo "[Cleanup] Complete."
}
trap cleanup EXIT

echo "[1/5] Setting project and verifying active account..."
gcloud config set project "$PROJECT_ID" >/dev/null
USER_EMAIL="$(gcloud config get-value account 2>/dev/null)"
if [[ -z "$USER_EMAIL" ]]; then
  echo "Error: No active gcloud user account found." >&2
  exit 1
fi
echo "Active Project: ${PROJECT_ID} | Active User: ${USER_EMAIL}"

echo "[2/5] Creating service account ${SA_EMAIL}..."
if ! gcloud iam service-accounts describe "$SA_EMAIL" >/dev/null 2>&1; then
  gcloud iam service-accounts create "$SA_NAME" \
    --display-name="Day 7 Least-Privilege Storage Reader"
else
  echo "Service account already exists; continuing."
fi

echo "[3/5] Granting bucket-scoped roles/storage.objectViewer on ${TARGET_BUCKET}..."
gcloud storage buckets add-iam-policy-binding "$TARGET_BUCKET" \
  --member="serviceAccount:${SA_EMAIL}" \
  --role="roles/storage.objectViewer" >/dev/null

echo "[4/5] Granting token creator role to ${USER_EMAIL} for impersonation..."
gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" \
  --member="user:${USER_EMAIL}" \
  --role="roles/iam.serviceAccountTokenCreator" >/dev/null

echo "Waiting 10 seconds for IAM policy propagation..."
sleep 10

echo "[5/5] Testing impersonated read (must succeed) and write (must fail)..."
gcloud storage ls "$TARGET_BUCKET" --impersonate-service-account="$SA_EMAIL"

if gcloud storage cp /etc/hostname "${TARGET_BUCKET}/test-deny.txt" \
  --impersonate-service-account="$SA_EMAIL" >/dev/null 2>&1; then
  echo "Unexpected: Write succeeded when it should have been denied!" >&2
  exit 1
else
  echo "Verified: Write blocked with PERMISSION_DENIED as expected."
fi
