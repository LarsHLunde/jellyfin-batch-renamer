#!/usr/bin/env bash
# Updates Name for items matching a path pattern in Jellyfin DB.
# Used when files were renamed/moved in filesystem and Jellyfin didn't catch that.

set -e

JELLYFIN_DB="/var/lib/jellyfin/data/jellyfin.db"

read -p "Have you stopped Jellyfin and backed up '$JELLYFIN_DB'? [y/N]: " bkp_ok
if [[ "$bkp_ok" != "y" ]]; then
  echo "Then go do it!"
  exit 0
fi

read -p "Item to search: " item
if [[ -z "$item" ]]; then
  echo "No name provided, exiting."
  exit 0
fi

printf "Searching for '$item'...\nFound paths:\n\n"
sqlite3 "$JELLYFIN_DB" -column "
SELECT
substr(Path, length(rtrim(Path, replace(Path, '/', ''))) + 1) AS Path
FROM BaseItems
WHERE Path LIKE '%$item%'
AND isFolder = 0
ORDER BY Path;
"

echo ""
read -p "Those items will be updated. Is this OK? [y/N]: " is_ok
if [[ "$is_ok" != "y" ]]; then
  printf "\nCancelled.\n"
  exit 0
fi

echo "Updating items..."
sqlite3 "$JELLYFIN_DB" "
BEGIN;
UPDATE BaseItems
SET Name = substr(Path, length(rtrim(Path, replace(Path, '/', ''))) + 1)
WHERE Path LIKE '%$item%'
AND isFolder = 0;
COMMIT;
"

echo "Finished."
