

# Day 5: `gcloud storage rsync`, Soft Delete & Object Restore

![Google Cloud](https://img.shields.io/badge/Google_Cloud-4285F4?style=flat&logo=googlecloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/GCS-CLI_%26_Buckets-34A853?style=flat&logo=googlecloud&logoColor=white)
![Progress](https://img.shields.io/badge/Sprint-Day_5_of_21-FBBC04?style=flat)

- **Integrity verification:** Downloaded `csv_to_markdown.py` back to `/tmp`, confirmed byte-for-byte identity with `diff -s`, and checked `crc32c` / `md5` hashes via `gcloud storage hash`.
- **Directory synchronization (`rsync`):** Synced `/tmp/gcs_sync_demo` to `gs://ananyaja-834815421407-python/sync-demo/` and used `--dry-run --delete-unmatched-destination-objects` to preview deletions before removing unmatched cloud objects.
- **Soft-delete policy & recovery:** Verified the bucket's default `604800`-second (7-day / 168-hour) soft-delete retention window, listed soft-deleted objects separately with `gcloud storage ls "<bucket>/**" --soft-deleted`, and restored objects with `gcloud storage restore`.
