import AppKit
import os.log
import QuickLookUI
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

            let resourceDir = templateURL.deletingLastPathComponent()

            pendingMarkdown = markdownString
            pendingBaseDir = url.deletingLastPathComponent().absoluteString
            completionHandler = handler

            webView.loadFileURL(templateURL, allowingReadAccessTo: resourceDir)

        } catch {
            os_log("Failed: %{public}@", log: logger, type: .error, error.localizedDescription)
            handler(error)
        }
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
