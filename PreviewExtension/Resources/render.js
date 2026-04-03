// MDPreview render.js — Markdown rendering orchestration

var _baseDir = '';

function renderMarkdown(text, baseDir) {
    _baseDir = baseDir || '';

    var md = window.markdownit({
        html: true,
        linkify: true,
        typographer: true,
        highlight: function(str, lang) {
            if (lang && hljs.getLanguage(lang)) {
                try {
                    return hljs.highlight(str, { language: lang }).value;
                } catch (_) {}
            }
            return '';
        }
    });

    // Plugins
    md.use(window.markdownitFootnote);
    md.use(window.markdownitTaskLists, { enabled: true, label: true });

    // Math support
    addMathSupport(md);

    // Render
    var html = md.render(text);
    document.getElementById('content').innerHTML = html;

    // Post-processing
    renderMathElements();
    rewriteImagePaths();
    lazyLoadMermaid();
}

// ============================================================
// Math support: $...$ for inline, $$...$$ for block
// ============================================================

function addMathSupport(md) {
    // Block math: $$...$$
    md.block.ruler.before('fence', 'math_block', function(state, startLine, endLine, silent) {
        var startPos = state.bMarks[startLine] + state.tShift[startLine];
        var maxPos = state.eMarks[startLine];
        if (startPos + 2 > maxPos) return false;
        if (state.src.charCodeAt(startPos) !== 0x24 || state.src.charCodeAt(startPos + 1) !== 0x24) return false;

        // Check if opening $$ has content on the same line
        var firstLine = state.src.slice(startPos + 2, maxPos).trim();

        if (silent) return true;

        var found = false;
        var nextLine = startLine;
        var content;

        // Single-line: $$ ... $$
        if (firstLine.length > 0 && firstLine.charCodeAt(firstLine.length - 1) === 0x24 &&
            firstLine.charCodeAt(firstLine.length - 2) === 0x24) {
            content = firstLine.slice(0, -2).trim();
            found = true;
        } else {
            // Multi-line
            nextLine = startLine;
            while (nextLine < endLine) {
                nextLine++;
                if (nextLine >= endLine) break;
                var lineStart = state.bMarks[nextLine] + state.tShift[nextLine];
                var lineMax = state.eMarks[nextLine];
                var line = state.src.slice(lineStart, lineMax).trim();
                if (line === '$$') {
                    found = true;
                    break;
                }
            }
            if (found) {
                var contentStart = state.bMarks[startLine + 1];
                var contentEnd = state.eMarks[nextLine - 1];
                content = firstLine ? firstLine + '\n' + state.src.slice(contentStart, contentEnd) :
                          state.src.slice(contentStart, contentEnd);
            }
        }

        if (!found) return false;

        state.line = nextLine + 1;
        var token = state.push('math_block', 'div', 0);
        token.content = content.trim();
        token.map = [startLine, state.line];
        token.markup = '$$';
        return true;
    });

    md.renderer.rules.math_block = function(tokens, idx) {
        return '<div class="math-block">' + escapeHtml(tokens[idx].content) + '</div>\n';
    };

    // Inline math: $...$
    md.inline.ruler.after('escape', 'math_inline', function(state, silent) {
        if (state.src.charCodeAt(state.pos) !== 0x24) return false;
        // Not $$
        if (state.src.charCodeAt(state.pos + 1) === 0x24) return false;

        var start = state.pos + 1;
        var end = start;
        var max = state.posMax;

        while (end < max) {
            if (state.src.charCodeAt(end) === 0x24) {
                // Found closing $
                if (end > start) {
                    if (silent) return true;
                    var token = state.push('math_inline', '', 0);
                    token.content = state.src.slice(start, end).trim();
                    token.markup = '$';
                    state.pos = end + 1;
                    return true;
                }
                return false;
            }
            if (state.src.charCodeAt(end) === 0x5C) { // backslash escape
                end += 2;
            } else {
                end++;
            }
        }
        return false;
    });

    md.renderer.rules.math_inline = function(tokens, idx) {
        return '<span class="math-inline">' + escapeHtml(tokens[idx].content) + '</span>';
    };
}

function escapeHtml(str) {
    return str.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

// ============================================================
// KaTeX rendering
// ============================================================

function renderMathElements() {
    document.querySelectorAll('.math-inline').forEach(function(el) {
        try {
            katex.render(el.textContent, el, { throwOnError: false, displayMode: false });
        } catch (e) {}
    });
    document.querySelectorAll('.math-block').forEach(function(el) {
        try {
            katex.render(el.textContent, el, { throwOnError: false, displayMode: true });
        } catch (e) {}
    });
}

// ============================================================
// Rewrite relative image paths to absolute file:// URLs
// ============================================================

function rewriteImagePaths() {
    if (!_baseDir) return;
    var base = _baseDir.replace(/\/+$/, '') + '/';
    document.querySelectorAll('#content img').forEach(function(img) {
        var src = img.getAttribute('src');
        if (src && !src.match(/^(?:[a-z][a-z0-9+.-]*:|\/\/|\/)/i)) {
            img.src = base + src;
        }
    });
}

// ============================================================
// Mermaid lazy loading
// ============================================================

function lazyLoadMermaid() {
    var mermaidBlocks = document.querySelectorAll('pre > code.language-mermaid');
    if (mermaidBlocks.length === 0) return;

    // Convert code blocks to mermaid divs
    mermaidBlocks.forEach(function(code) {
        var pre = code.parentElement;
        var div = document.createElement('div');
        div.className = 'mermaid';
        div.textContent = code.textContent;
        pre.parentElement.replaceChild(div, pre);
    });

    // Dynamically load mermaid.min.js from bundle resources
    var script = document.createElement('script');
    script.src = 'mermaid.min.js';
    script.onload = function() {
        var isDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
        mermaid.initialize({
            startOnLoad: false,
            theme: isDark ? 'dark' : 'default',
            securityLevel: 'strict'
        });
        mermaid.run();
    };
    document.head.appendChild(script);
}
