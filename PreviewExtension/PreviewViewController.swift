import AppKit
import os.log
import QuickLookUI
import UniformTypeIdentifiers
import WebKit

private let logger = OSLog(
    subsystem: "me.zhanghai.mdpreview.PreviewExtension",
    category: "preview"
)

class PreviewViewController: NSViewController, QLPreviewingController {

    private var webView: WKWebView!
    private var pendingMarkdown: String?
    private var pendingBaseDir: String?
    private var completionHandler: ((Error?) -> Void)?

    override var nibName: NSNib.Name? { nil }

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")

        webView = WKWebView(
            frame: NSRect(x: 0, y: 0, width: 800, height: 600),
            configuration: config
        )
        webView.autoresizingMask = [.width, .height]
        webView.setValue(false, forKey: "drawsBackground")
        webView.navigationDelegate = self

        self.view = webView
    }

    func preparePreviewOfFile(
        at url: URL, completionHandler handler: @escaping (Error?) -> Void
    ) {
        os_log("Previewing: %{public}@", log: logger, type: .error, url.lastPathComponent)

        do {
            let markdownString: String
            if let utf8 = try? String(contentsOf: url, encoding: .utf8) {
                markdownString = utf8
            } else {
                markdownString = try String(contentsOf: url)
            }

            let bundle = Bundle(for: type(of: self))
            guard let templateURL = bundle.url(forResource: "template", withExtension: "html") else {
                os_log("Template not found", log: logger, type: .error)
                handler(NSError(domain: "MDPreview", code: 1,
                                userInfo: [NSLocalizedDescriptionKey: "Template not found"]))
                return
            }

            let baseDir = url.deletingLastPathComponent()
            let processed = embedLocalImages(in: markdownString, baseDir: baseDir)

            pendingMarkdown = processed
            pendingBaseDir = baseDir.absoluteString
            completionHandler = handler

            webView.loadFileURL(templateURL, allowingReadAccessTo: URL(fileURLWithPath: "/"))

        } catch {
            os_log("Failed: %{public}@", log: logger, type: .error, error.localizedDescription)
            handler(error)
        }
    }

    private func embedLocalImages(in markdown: String, baseDir: URL) -> String {
        var result = markdown

        result = replaceMatches(
            in: result,
            pattern: #"!\[([^\]]*)\]\(([^)]+)\)"#
        ) { match, source in
            guard
                let fullRange = Range(match.range, in: source),
                let altRange = Range(match.range(at: 1), in: source),
                let destinationRange = Range(match.range(at: 2), in: source),
                let destination = markdownDestination(from: String(source[destinationRange])),
                let dataURI = localImageDataURI(for: destination.path, baseDir: baseDir)
            else {
                return nil
            }

            let alt = String(source[altRange])
            return (fullRange, "![\(alt)](\(dataURI)\(destination.suffix))")
        }

        result = replaceMatches(
            in: result,
            pattern: #"(?mi)^\[([^\]]+)\]:[ \t]*(?:<([^>]+)>|(\S+))(.*)$"#
        ) { match, source in
            guard
                let fullRange = Range(match.range, in: source),
                let labelRange = Range(match.range(at: 1), in: source),
                let remainderRange = Range(match.range(at: 4), in: source)
            else {
                return nil
            }

            let path: String
            if let wrappedRange = Range(match.range(at: 2), in: source) {
                path = String(source[wrappedRange])
            } else if let bareRange = Range(match.range(at: 3), in: source) {
                path = String(source[bareRange])
            } else {
                return nil
            }

            guard let dataURI = localImageDataURI(for: path, baseDir: baseDir) else {
                return nil
            }

            let label = String(source[labelRange])
            let remainder = String(source[remainderRange])
            return (fullRange, "[\(label)]: \(dataURI)\(remainder)")
        }

        result = replaceMatches(
            in: result,
            pattern: #"(?i)<img\b([^>]*?)\bsrc\s*=\s*(['"])(.*?)\2([^>]*)>"#
        ) { match, source in
            guard
                let fullRange = Range(match.range, in: source),
                let prefixRange = Range(match.range(at: 1), in: source),
                let quoteRange = Range(match.range(at: 2), in: source),
                let srcRange = Range(match.range(at: 3), in: source),
                let suffixRange = Range(match.range(at: 4), in: source),
                let dataURI = localImageDataURI(for: String(source[srcRange]), baseDir: baseDir)
            else {
                return nil
            }

            let prefix = String(source[prefixRange])
            let quote = String(source[quoteRange])
            let suffix = String(source[suffixRange])
            return (fullRange, "<img\(prefix)src=\(quote)\(dataURI)\(quote)\(suffix)>")
        }

        return result
    }

    private func replaceMatches(
        in source: String,
        pattern: String,
        transform: (NSTextCheckingResult, String) -> (Range<String.Index>, String)?
    ) -> String {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return source
        }

        var result = source
        let matches = regex.matches(in: source, range: NSRange(source.startIndex..., in: source))
        for match in matches.reversed() {
            guard let (range, replacement) = transform(match, source) else { continue }
            result.replaceSubrange(range, with: replacement)
        }
        return result
    }

    private func markdownDestination(from rawValue: String) -> (path: String, suffix: String)? {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        if trimmed.hasPrefix("<"), let end = trimmed.firstIndex(of: ">") {
            let path = String(trimmed[trimmed.index(after: trimmed.startIndex)..<end])
            let suffix = String(trimmed[trimmed.index(after: end)...])
            return (path, suffix)
        }

        guard let separator = trimmed.firstIndex(where: \.isWhitespace) else {
            return (trimmed, "")
        }

        let path = String(trimmed[..<separator])
        let suffix = String(trimmed[separator...])
        return (path, suffix)
    }

    private func localImageDataURI(for rawPath: String, baseDir: URL) -> String? {
        guard let imageURL = localImageURL(for: rawPath, baseDir: baseDir) else {
            return nil
        }
        guard let data = try? Data(contentsOf: imageURL), data.count < 10_000_000 else {
            return nil
        }

        let ext = imageURL.pathExtension.lowercased()
        let mime = UTType(filenameExtension: ext)?.preferredMIMEType ?? "application/octet-stream"
        let b64 = data.base64EncodedString()
        return "data:\(mime);base64,\(b64)"
    }

    private func localImageURL(for rawPath: String, baseDir: URL) -> URL? {
        let path = rawPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !path.isEmpty else { return nil }

        let lowercased = path.lowercased()
        if lowercased.hasPrefix("http://")
            || lowercased.hasPrefix("https://")
            || lowercased.hasPrefix("data:")
            || lowercased.hasPrefix("//")
        {
            return nil
        }

        if lowercased.hasPrefix("file://"), let fileURL = URL(string: path), fileURL.isFileURL {
            return fileURL
        }

        if URL(string: path)?.scheme != nil {
            return nil
        }

        if path.hasPrefix("/") {
            return URL(fileURLWithPath: path)
        }

        return baseDir.appendingPathComponent(path)
    }

    private func injectMarkdown() {
        guard let markdown = pendingMarkdown else { return }
        let baseDir = (pendingBaseDir ?? "")
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "'", with: "\\'")
        pendingMarkdown = nil
        pendingBaseDir = nil

        let base64 = Data(markdown.utf8).base64EncodedString()
        let js = "renderMarkdown(decodeURIComponent(escape(atob('\(base64)'))), '\(baseDir)');"

        webView.evaluateJavaScript(js) { [weak self] _, error in
            if let error = error {
                os_log("JS error: %{public}@", log: logger, type: .error, error.localizedDescription)
            }
            self?.completionHandler?(error)
            self?.completionHandler = nil
        }
    }
}

extension PreviewViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        os_log("didFinish navigation", log: logger, type: .error)
        injectMarkdown()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        os_log("didFail: %{public}@", log: logger, type: .error, error.localizedDescription)
        completionHandler?(error)
        completionHandler = nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        os_log("didFailProvisional: %{public}@", log: logger, type: .error, error.localizedDescription)
        completionHandler?(error)
        completionHandler = nil
    }
}
