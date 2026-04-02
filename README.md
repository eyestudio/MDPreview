# MDPreview

A macOS Quick Look extension for beautifully rendered Markdown preview. Select any `.md` file in Finder and press Space to preview.

## Features

- **GFM Support** — Tables, task lists, strikethrough
- **Syntax Highlighting** — Code blocks with language detection (highlight.js)
- **Math Rendering** — Inline `$...$` and block `$$...$$` formulas (KaTeX)
- **Mermaid Diagrams** — Lazy-loaded for performance
- **Footnotes** — With back-references
- **Dark / Light Mode** — Automatically follows system appearance
- **Typora-inspired Theme** — Clean, readable typography

## Requirements

- macOS 12.0 (Monterey) or later
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (for building from source)

## Install

### Download

1. Download `MDPreview-1.0.dmg` from [Releases](https://github.com/eyes-Personal/MDPreview/releases)
2. Drag `MDPreview.app` to `/Applications`
3. Open the app once to register the extension

### Build from Source

```bash
# 1. Clone
git clone https://github.com/eyes-Personal/MDPreview.git
cd MDPreview

# 2. Download JS dependencies
bash Scripts/download-deps.sh

# 3. Generate Xcode project
xcodegen generate

# 4. Build
xcodebuild -project MDPreview.xcodeproj -scheme MDPreview -configuration Release build

# 5. Deploy
bash deploy.sh
```

## Tech Stack

- **Swift** + Quick Look Preview Extension (`QLPreviewingController`)
- **WKWebView** for HTML rendering
- **markdown-it** — Markdown parser with GFM + footnote + task-list plugins
- **highlight.js** — Syntax highlighting
- **KaTeX** — Math formula rendering
- **Mermaid** — Diagram rendering (lazy-loaded)
- **XcodeGen** — Project generation

## License

MIT
