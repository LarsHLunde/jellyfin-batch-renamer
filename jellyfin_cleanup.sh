#!/usr/bin/env bash
# Removes provided item (folder / library / collection / etc) from Jellyfin DB.
# Used when files were deleted / renamed in filesystem and Jellyfin didn't caught that.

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

printf "Searching for '$item'...\nFound (Id, Name, Type, Path, ChildrenCount):\n\n"
sqlite3 "$JELLYFIN_DB" -column "
  SELECT p.Id, p.Name, p.Type, p.Path, COUNT(ch.Id) as ChildrenCount
  FROM BaseItems as p
  LEFT JOIN BaseItems as ch on ch.ParentId == p.Id
  WHERE p.Name LIKE '%$item%'
  GROUP BY p.Id
  ORDER BY p.Type, p.Name;
"

echo ""
read -p "All of those items and their children will be deleted. Is this OK? [y/N]: " is_ok
if [[ "$is_ok" != "y" ]]; then
  printf "\nCancelled.\n"
  exit 0
fi

echo "Deleting items..."
sqlite3 "$JELLYFIN_DB" "
  BEGIN TRANSACTION;
    DELETE FROM BaseItems WHERE ParentId in (SELECT Id FROM BaseItems WHERE Name LIKE '%$item%');
    DELETE FROM BaseItems WHERE Id in (SELECT Id FROM BaseItems WHERE Name LIKE '%$item%');
  COMMIT;
"

printf "Searching for '$item' again (should be empty)...\nFound (Id, Name, Type, Path, ChildrenCount):\n\n"sqlite3 "$JELLYFIN_DB" -column "
  SELECT p.Id, p.Name, p.Type, p.Path, COUNT(ch.Id) as ChildrenCount
  FROM BaseItems as p
  LEFT JOIN BaseItems as ch on ch.ParentId == p.Id
  WHERE p.Name LIKE '%$item%'
  GROUP BY p.Id
  ORDER BY p.Type, p.Name;
"

echo "Finished."
