#!/bin/bash
set -e

RESOURCES_DIR="$(cd "$(dirname "$0")/../PreviewExtension/Resources" && pwd)"

mkdir -p "$RESOURCES_DIR"

echo "=== Downloading markdown-it ==="
curl -sL "https://cdn.jsdelivr.net/npm/markdown-it@14/dist/markdown-it.min.js" -o "$RESOURCES_DIR/markdown-it.min.js"

echo "=== Downloading markdown-it-footnote ==="
curl -sL "https://cdn.jsdelivr.net/npm/markdown-it-footnote@4/dist/markdown-it-footnote.min.js" -o "$RESOURCES_DIR/markdown-it-footnote.min.js"

echo "=== Downloading markdown-it-task-lists ==="
curl -sL "https://cdn.jsdelivr.net/npm/markdown-it-task-lists@2/dist/markdown-it-task-lists.min.js" -o "$RESOURCES_DIR/markdown-it-task-lists.min.js"

echo "=== Downloading highlight.js ==="
curl -sL "https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@11/build/highlight.min.js" -o "$RESOURCES_DIR/highlight.min.js"

echo "=== Downloading KaTeX ==="
curl -sL "https://cdn.jsdelivr.net/npm/katex@0.16/dist/katex.min.js" -o "$RESOURCES_DIR/katex.min.js"
curl -sL "https://cdn.jsdelivr.net/npm/katex@0.16/dist/katex.min.css" -o "$RESOURCES_DIR/katex.min.css"

echo "=== Downloading KaTeX fonts (woff2 only) ==="
KATEX_FONTS=(
    "KaTeX_AMS-Regular.woff2"
    "KaTeX_Caligraphic-Bold.woff2"
    "KaTeX_Caligraphic-Regular.woff2"
    "KaTeX_Fraktur-Bold.woff2"
    "KaTeX_Fraktur-Regular.woff2"
    "KaTeX_Main-Bold.woff2"
    "KaTeX_Main-BoldItalic.woff2"
    "KaTeX_Main-Italic.woff2"
    "KaTeX_Main-Regular.woff2"
    "KaTeX_Math-BoldItalic.woff2"
    "KaTeX_Math-Italic.woff2"
    "KaTeX_SansSerif-Bold.woff2"
    "KaTeX_SansSerif-Italic.woff2"
    "KaTeX_SansSerif-Regular.woff2"
    "KaTeX_Script-Regular.woff2"
    "KaTeX_Size1-Regular.woff2"
    "KaTeX_Size2-Regular.woff2"
    "KaTeX_Size3-Regular.woff2"
    "KaTeX_Size4-Regular.woff2"
    "KaTeX_Typewriter-Regular.woff2"
)
# Download fonts to same Resources directory (flat layout for Xcode bundling)
for font in "${KATEX_FONTS[@]}"; do
    curl -sL "https://cdn.jsdelivr.net/npm/katex@0.16/dist/fonts/$font" -o "$RESOURCES_DIR/$font"
done

# Fix KaTeX CSS font paths: fonts/ -> flat (same directory)
sed -i '' 's|url(fonts/|url(|g' "$RESOURCES_DIR/katex.min.css"

echo "=== Downloading Mermaid ==="
curl -sL "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.min.js" -o "$RESOURCES_DIR/mermaid.min.js"

echo ""
echo "=== All dependencies downloaded ==="
ls -lh "$RESOURCES_DIR"/*.min.* 2>/dev/null
echo ""
echo "Fonts:"
ls "$RESOURCES_DIR"/*.woff2 2>/dev/null
