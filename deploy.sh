#!/bin/bash
set -e
SRC=$(find ~/Library/Developer/Xcode/DerivedData -path "*/MDPreview-*/Build/Products/Debug/MDPreview.app" -maxdepth 5 2>/dev/null | head -1)
if [ -z "$SRC" ]; then
    echo "Error: Cannot find built app. Build in Xcode first."
    exit 1
fi
echo "Source: $SRC"

# Try /Applications first (needs sudo), fallback to ~/Applications
if [ -w "/Applications" ] || sudo -n true 2>/dev/null; then
    sudo rm -rf "/Applications/MDPreview.app"
    sudo cp -R "$SRC" /Applications/
    open "/Applications/MDPreview.app"
    echo "Installed to /Applications/"
else
    mkdir -p ~/Applications
    rm -rf ~/Applications/MDPreview.app
    cp -R "$SRC" ~/Applications/
    open ~/Applications/MDPreview.app
    echo "Installed to ~/Applications/"
fi

qlmanage -r
killall QuickLookUIService 2>/dev/null || true
killall PreviewExtension 2>/dev/null || true
echo "Done! Try: qlmanage -p /path/to/file.md"
