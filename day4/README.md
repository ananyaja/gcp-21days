# Day 4: Google Cloud Storage (`gcloud storage`) CLI & Object Metadata

![Google Cloud](https://img.shields.io/badge/Google_Cloud-4285F4?style=flat&logo=googlecloud&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/GCS-CLI_%26_Buckets-34A853?style=flat&logo=googlecloud&logoColor=white)
![Progress](https://img.shields.io/badge/Sprint-Day_4_of_21-FBBC04?style=flat)

- **Object lifecycle:** Practiced `cp`, `ls -l`, `mv` (rename), and `rm` in `gs://ananyaja-834815421407-python/`.
- **Flat namespace:** Verified that `backup/` prefixes are created implicitly on copy and disappear when empty.
- **Object metadata:** Checked `content_type`, `size`, checksums (`crc32c_hash`, `md5_hash`), and `metageneration` increments during custom metadata updates.
