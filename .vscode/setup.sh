#!/bin/bash

# Define colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}== Antigravity / VS Code / Cursor Environment Setup Script ==${NC}"

# Get the directory where the script is located
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
EXT_JSON_PATH="${SCRIPT_DIR}/extensions.json"

if [ ! -f "$EXT_JSON_PATH" ]; then
    echo -e "${YELLOW}[Error] extensions.json not found at: $EXT_JSON_PATH${NC}"
    exit 1
fi

# 1. Detect IDE executables
IDE_CMD=""
IDE_NAME=""

# Check path or common macOS application bundle locations
if [ -f "/Applications/Antigravity IDE.app/Contents/Resources/app/bin/antigravity-ide" ]; then
    IDE_CMD="/Applications/Antigravity IDE.app/Contents/Resources/app/bin/antigravity-ide"
    IDE_NAME="Antigravity IDE"
elif command -v antigravity-ide &> /dev/null; then
    IDE_CMD="antigravity-ide"
    IDE_NAME="Antigravity IDE"
elif command -v code &> /dev/null; then
    IDE_CMD="code"
    IDE_NAME="VS Code"
elif [ -f "/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code" ]; then
    IDE_CMD="/Applications/Visual Studio Code.app/Contents/Resources/app/bin/code"
    IDE_NAME="VS Code"
elif command -v cursor &> /dev/null; then
    IDE_CMD="cursor"
    IDE_NAME="Cursor"
elif [ -f "/Applications/Cursor.app/Contents/Resources/app/bin/code" ]; then
    IDE_CMD="/Applications/Cursor.app/Contents/Resources/app/bin/code"
    IDE_NAME="Cursor"
fi

if [ -z "$IDE_CMD" ]; then
    echo -e "${YELLOW}[Warning] No IDE CLI (antigravity-ide, code, cursor) detected in PATH or typical Applications folders.${NC}"
    echo -e "Please ensure your IDE CLI is installed and added to PATH, then run this script again."
    exit 1
fi

echo -e "${GREEN}[Info] Detected IDE: $IDE_NAME ($IDE_CMD)${NC}"

# Recommended extensions from extensions.json
# Parse JSON using grep/sed to avoid external dependency like jq
EXTENSIONS=$(grep -o '"[^"]*"' "$EXT_JSON_PATH" | tr -d '"' | grep -v 'recommendations')

for ext in $EXTENSIONS; do
    echo -e "${BLUE}[Installing] $ext...${NC}"
    
    # Special case: shengchen.vscode-checkstyle on Antigravity IDE
    if [ "$ext" = "shengchen.vscode-checkstyle" ] && [ "$IDE_NAME" = "Antigravity IDE" ]; then
        # Check if already installed
        if "$IDE_CMD" --list-extensions | grep -qi "shengchen.vscode-checkstyle"; then
            echo -e "${GREEN}[Skip] $ext is already installed.${NC}"
        else
            echo -e "${YELLOW}[Info] $ext is not in Antigravity Marketplace. Downloading VSIX...${NC}"
            VSIX_TMP="/tmp/shengchen.vscode-checkstyle.vsix"
            curl -L -o "$VSIX_TMP" "https://shengchen.gallery.vsassets.io/_apis/public/gallery/publisher/shengchen/extension/vscode-checkstyle/latest/assetbyname/Microsoft.VisualStudio.Services.VSIXPackage"
            if [ -f "$VSIX_TMP" ]; then
                echo -e "${BLUE}[Installing] Installing from VSIX...${NC}"
                "$IDE_CMD" --install-extension "$VSIX_TMP" --force
                rm -f "$VSIX_TMP"
            else
                echo -e "${YELLOW}[Error] Failed to download VSIX for $ext.${NC}"
            fi
        fi
    else
        # Regular installation
        if "$IDE_CMD" --list-extensions | grep -qi "$ext"; then
            echo -e "${GREEN}[Skip] $ext is already installed.${NC}"
        else
            "$IDE_CMD" --install-extension "$ext"
        fi
    fi
done

echo -e "${GREEN}== Setup Completed successfully! ==${NC}"
