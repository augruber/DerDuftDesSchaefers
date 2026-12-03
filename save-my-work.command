#!/bin/bash

# Move to the folder where this script lives (the repo root)
cd "$(dirname "$0")"

echo "================================================"
echo "  Saving your work..."
echo "================================================"
echo ""

has_local_changes() {
    ! git diff --quiet || ! git diff --cached --quiet || [ -n "$(git ls-files --others --exclude-standard)" ]
}

echo "Checking for updates from the cloud..."
echo ""

# Pull refuses to run while her edits are unsaved in git, so set them aside first.
STASHED=0
if has_local_changes; then
    git stash push -u -m "save-my-work"
    if [ $? -ne 0 ]; then
        echo ""
        echo "❌ Could not set your changes aside before updating."
        echo "   Please ask Aurel for help!"
        echo ""
        read -n 1 -s -r -p "Press any key to close..."
        exit 1
    fi
    STASHED=1
fi

git pull --rebase

if [ $? -ne 0 ]; then
    if [ "$STASHED" -eq 1 ]; then
        git stash pop
    fi
    echo ""
    echo "❌ Could not sync with the cloud."
    echo "   Please ask Aurel for help!"
    echo ""
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
fi

if [ "$STASHED" -eq 1 ]; then
    git stash pop
    if [ $? -ne 0 ]; then
        echo ""
        echo "❌ Your changes overlap with updates from the cloud."
        echo "   Please ask Aurel for help!"
        echo ""
        read -n 1 -s -r -p "Press any key to close..."
        exit 1
    fi
fi

if ! has_local_changes; then
    echo ""
    echo "✅ Nothing new to save — your work is already up to date!"
    echo ""
    echo "You can close this window."
    read -n 1 -s -r -p "Press any key to close..."
    exit 0
fi

# Stage everything
git add --all

# Commit with a friendly message and timestamp
TIMESTAMP=$(date "+%B %d, %Y at %H:%M")
git commit -m "Mom's changes — $TIMESTAMP"

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Something went wrong while saving locally."
    echo "   Please ask Aurel for help!"
    echo ""
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
fi

echo ""
echo "Uploading to the cloud..."
echo ""

git push

if [ $? -ne 0 ]; then
    echo ""
    echo "================================================"
    echo "  ❌ Upload failed!"
    echo "  Your work is saved locally, but could not"
    echo "  be uploaded. Please ask Aurel for help!"
    echo "================================================"
    echo ""
    read -n 1 -s -r -p "Press any key to close..."
    exit 1
fi

echo ""
echo "================================================"
echo "  ✅ All done! Your work has been saved and"
echo "     uploaded successfully."
echo "================================================"
echo ""
read -n 1 -s -r -p "Press any key to close..."
