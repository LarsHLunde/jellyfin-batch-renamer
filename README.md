# Jellyfin Batch Renamer
Rename files in Jellyfin to their original filenames for better sorting.

## Usage
```
curl -O https://raw.githubusercontent.com/LarsHLunde/jellyfin-batch-renamer/refs/heads/main/jellyfin_rename.sh
chmod +x jellyfin_rename.sh
```  
Set the database file at the top of the script,  
shut down Jellyfin, run the script:  
```
./jellyfin_rename.sh
``` 
Start Jellyfin again.  

## Inspiration
This script is heavily inspired by, and for the most part copied,  
from this article I found for fixing the Jellyfin indexer when it breaks:  
https://dev.to/noridv/pain-suffering-cleanup-jellyfin-libraries-38m7  

In case that article ever dies, I've also added the code from that  
article to this repo as well.  

Feel free to take inspiration and make your own scripts to make Jellyfin better.  
