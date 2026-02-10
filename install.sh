#!/bin/bash

# yFiles Claude Plugin - Quick Installation Script
# Usage: ./install.sh [destination]

set -e

PLUGIN_NAME="yfiles-for-html-claude-plugin"
DEFAULT_DEST="$HOME/.claude/plugins/$PLUGIN_NAME"
DEST="${1:-$DEFAULT_DEST}"

echo "🔧 Installing yFiles Claude Plugin..."
echo ""

# Check if destination exists
if [ -d "$DEST" ]; then
    read -p "⚠️  Plugin already exists at $DEST. Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Installation cancelled"
        exit 1
    fi
    rm -rf "$DEST"
fi

# Create destination directory
echo "📁 Creating directory: $DEST"
mkdir -p "$DEST"

# Copy plugin files
echo "📋 Copying plugin files..."
cp -r .claude-plugin "$DEST/"
cp -r skills "$DEST/"
cp README.md "$DEST/"
cp LICENSE "$DEST/"
cp CHANGELOG.md "$DEST/"

echo ""
echo "✅ Installation complete!"
echo ""
echo "Plugin installed to: $DEST"
echo ""
echo "📚 Available skills:"
ls -1 "$DEST/skills" | sed 's/^/  - \/yfiles:/' | sed 's/yfiles-//'
echo ""
echo "🚀 Usage:"
echo "  - Skills will be auto-activated based on context"
echo "  - Or invoke explicitly: /yfiles:init, /yfiles:layout, etc."
echo ""
echo "📖 Documentation:"
echo "  View README: cat $DEST/README.md"
echo ""
echo "🔄 To update, run this script again"
echo ""
