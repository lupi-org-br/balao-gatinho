#!/bin/bash
echo "Syncing in background..."
(
    git add .
    git commit -m "Snapshot: $(date)" 
    git push --quiet &>/dev/null 
) &