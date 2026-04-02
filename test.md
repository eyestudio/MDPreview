# MDPreview Test

This is a **test file** for the MDPreview Quick Look extension.

## Features

### Text Formatting
- **Bold text**
- *Italic text*
- ~~Strikethrough~~
- `inline code`
- [Link to GitHub](https://github.com)

### Task List
- [x] Create project structure
- [x] Download JS dependencies
- [x] Write CSS theme
- [ ] Test Quick Look preview

### Table

| Feature | Status | Note |
|---------|--------|------|
| GFM Tables | ✅ | Striped rows |
| Task Lists | ✅ | With checkboxes |
| Code Highlight | ✅ | highlight.js |
| Math (KaTeX) | ✅ | Inline & block |
| Mermaid | ✅ | Lazy loaded |
| Footnotes | ✅ | With back-ref |

### Code Block

```python
def fibonacci(n):
    """Generate Fibonacci sequence up to n."""
    a, b = 0, 1
    while a < n:
        yield a
        a, b = b, a + b

for num in fibonacci(100):
    print(num)
```

```javascript
const greeting = (name) => {
    return `Hello, ${name}! Welcome to MDPreview.`;
};
console.log(greeting('World'));
```

### Blockquote

> "The best way to predict the future is to invent it."
> — Alan Kay

### Math

Inline math: $E = mc^2$

Block math:

$$
\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}
$$

$$
\sum_{n=1}^{\infty} \frac{1}{n^2} = \frac{\pi^2}{6}
$$

### Mermaid Diagram

```mermaid
graph TD
    A[Markdown File] --> B[Quick Look Extension]
    B --> C[WKWebView]
    C --> D[markdown-it Parser]
    D --> E[HTML + CSS]
    E --> F[Rendered Preview]
    D --> G[highlight.js]
    D --> H[KaTeX]
    D --> I[Mermaid]
```

### Footnotes

This is a sentence with a footnote[^1]. And another one[^2].

[^1]: This is the first footnote content.
[^2]: This is the second footnote, with **bold** text.

---

*MDPreview v1.0 — Typora-style Markdown Quick Look for macOS*
