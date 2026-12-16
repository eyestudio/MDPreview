# MDPreview

[English](README.md) | 简体中文

macOS 的 Markdown 快速查看（Quick Look）扩展：在 Finder 里选中任意 `.md` 文件，按空格就能看到排版好的预览。

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/preview-dark.webp">
  <img src="docs/preview-light.webp" alt="MDPreview 预览一份含标题、任务列表、表格和代码高亮的 Markdown 文件" width="720">
</picture>

## 功能

- **GitHub 风格 Markdown**：表格、任务列表、删除线
- **代码高亮**：自动识别语言（highlight.js）
- **数学公式**：行内 `$...$` 和块级 `$$...$$`（KaTeX）
- **Mermaid 图表**：文档里有图表时才加载
- **脚注**：带回跳链接
- **本地图片**：Markdown 文件旁边用相对路径引用的图片可以正常显示
- **深色 / 浅色模式**：跟随系统外观
- **参考 Typora 的主题**：干净、易读的排版

## 系统要求

- macOS 12.0（Monterey）或更新版本
- 从源码编译需要 Xcode 和 [XcodeGen](https://github.com/yonaskolb/XcodeGen)

## 安装

### 直接下载

1. 在 [Releases](https://github.com/eyestudio/MDPreview/releases) 下载最新的 `MDPreview-x.y.z.dmg`。
2. 把 `MDPreview.app` 拖到「应用程序」。
3. 打开一次 App，让系统注册快速查看扩展。

如果按空格没有出现预览：到 **系统设置 → 通用 → 登录项与扩展** 的「快速查看」里确认 MDPreview 已打开，再在终端运行 `qlmanage -r`。

### 从源码编译

```bash
git clone https://github.com/eyestudio/MDPreview.git
cd MDPreview

# 下载 JS 依赖（markdown-it、highlight.js、KaTeX、Mermaid）
bash Scripts/download-deps.sh

# 生成 Xcode 工程
xcodegen generate

# 编译（Debug，产物在 Xcode 的 DerivedData 里）
xcodebuild -project MDPreview.xcodeproj -scheme MDPreview -configuration Debug build

# 把编译好的 App 复制到「应用程序」（或 ~/Applications），并重置快速查看
bash deploy.sh
```

仓库里的 `test.md` 覆盖了所有支持的语法，编译后可以用 `qlmanage -p test.md` 检查效果。

## 工作原理

- 快速查看预览扩展（`QLPreviewingController`）把内置的 HTML 模板加载进 `WKWebView`。
- Markdown 原文交给 `render.js`，用 markdown-it 及其脚注、任务列表插件渲染，再套用 highlight.js、KaTeX，需要时加载 Mermaid。
- Xcode 工程由 XcodeGen 根据 `project.yml` 生成。

## 许可证

[MIT](LICENSE) © 2026 eyestudio

JS 库在编译时下载，各自沿用原许可证：markdown-it（MIT）、markdown-it-footnote（MIT）、markdown-it-task-lists（ISC）、highlight.js（BSD-3-Clause）、KaTeX（MIT）、Mermaid（MIT）。
