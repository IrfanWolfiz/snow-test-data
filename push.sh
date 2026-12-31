#!/bin/bash
# Commit and push laptops.csv so ServiceNow fetches the latest version.
set -e
cd "$(dirname "$0")"
MSG="${1:-update laptops.csv}"
git add laptops.csv
if git diff --cached --quiet; then
  echo "No changes in laptops.csv"
  exit 0
fi
git commit -m "$MSG"
git push
echo "Pushed. In ServiceNow run: Scheduled Imports > Fetch Laptops > Execute Now"
