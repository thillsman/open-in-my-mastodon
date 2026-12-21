// Created by Tyler Hillsman on 12/20/26.

import WebKit

// The first navigation loads a local HTML fixture. Capture and cancel any redirect.
@MainActor
final class Navigation: NSObject, WKNavigationDelegate {
    var target: URL?
    var started = false

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        if !started {
            started = true
            return .allow
        }
        target = action.request.url
        return .cancel
    }
}

@main
@MainActor
struct WebKitTests {
    static let folder = URL(filePath: FileManager.default.currentDirectoryPath).appending(path: "Extension/")
    static let controller = WKWebExtensionController(configuration: .nonPersistent())

    static func main() async throws {
        let webExtension = try await WKWebExtension(resourceBaseURL: folder)
        precondition(webExtension.errors.isEmpty, "\(webExtension.errors)")
        let context = WKWebExtensionContext(for: webExtension)
        context.hasAccessToPrivateData = true
        context.setPermissionStatus(.grantedExplicitly, for: .storage)
        try controller.load(context)
        for server in ["hachyderm.io", "mastodon.social", "example.org"] {
            context.setPermissionStatus(.grantedExplicitly, for: URL(string: "https://\(server)/")!)
        }

        let post = "https://hachyderm.io/@samhenrigold/117821545698170244"
        let object = "https://hachyderm.io/users/samhenrigold/statuses/117821545698170244"
        let html = "<html><head><link rel='alternate' type='application/activity+json' href='\(object)'></head><body></body></html>"
        let original = "https://hachyderm.io/@samhenrigold/117820481475553172"
        let originalHTML = html.replacingOccurrences(of: "117821545698170244", with: "117820481475553172")
        let target = "https://mastodon.social/authorize_interaction?uri=https%3A%2F%2Fhachyderm.io%2F%40samhenrigold%2F117821545698170244"
        try await check(post, html, target)
        try await check(original, originalHTML, target.replacingOccurrences(of: "117821545698170244", with: "117820481475553172"))
        try await check(post + "/?utm_source=test&uri=oops#fragment", html, target)
        try await check(post, html, target, standalone: true)
        try await check(post + "#original", html, nil)
        try await check(post, "<html>No metadata</html>", nil)
        try await check(post, originalHTML, nil)
        try await check(post, html.replacingOccurrences(of: "hachyderm.io", with: "example.org"), nil)
        try await check(post.replacingOccurrences(of: "hachyderm.io", with: "mastodon.social"),
                        html.replacingOccurrences(of: "hachyderm.io", with: "mastodon.social"), nil)
        try await check("https://hachyderm.io/@samhenrigold", html, nil)
        try await check("https://hachyderm.io/authorize_interaction?uri=\(post)", html, nil)
        try await check(object, html, "https://mastodon.social/authorize_interaction?uri=https%3A%2F%2Fhachyderm.io%2Fusers%2Fsamhenrigold%2Fstatuses%2F117821545698170244")

        let login = """
            <script id="initial-state" type="application/json">{}</script>
            <div id="mastodon"><nav><a href="/home"></a><a href="/notifications"></a></nav></div>
            """
        try await check("https://mastodon.social/home", login, nil)
        let logout = login.replacingOccurrences(of: "/notifications", with: "/auth/sign_in")
        try await check("https://mastodon.social/explore", logout, nil)
        try await check("https://example.org/home", login, nil)
        try await check(post, html, target)
        try await checkSettings(context: context, post: post, html: html, target: target)
        precondition(context.errors.isEmpty, "\(context.errors)")
        print("WebKit checks passed")
    }

    static func check(_ source: String, _ html: String, _ expected: String?, standalone: Bool = false) async throws {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        if standalone {
            let source = try String(contentsOf: folder.appending(path: "open-in-my-mastodon.user.js"), encoding: .utf8)
            configuration.userContentController.addUserScript(WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        } else {
            configuration.webExtensionController = controller
        }
        let view = WKWebView(frame: .zero, configuration: configuration)
        let nav = Navigation()
        view.navigationDelegate = nav
        view.loadHTMLString(html, baseURL: URL(string: source))
        for _ in 0..<150 {
            try await Task.sleep(for: .milliseconds(20))
            if nav.target != nil || (!view.isLoading && expected == nil) { break }
        }
        if expected == nil { try await Task.sleep(for: .milliseconds(150)) }
        guard nav.started, nav.target?.absoluteString == expected, expected != nil || view.url?.absoluteString == source else {
            print("Failed", source, "expected", expected as Any, "got", nav.target as Any, "page", view.url as Any)
            exit(1)
        }
        print("PASS", source, standalone ? "(standalone)" : "")
    }

    static func checkSettings(context: WKWebExtensionContext, post: String, html: String, target: String) async throws {
        let popup = WKWebView(frame: .zero, configuration: context.webViewConfiguration!)
        popup.load(URLRequest(url: context.baseURL.appending(path: "settings.html")))
        for _ in 0..<100 {
            try await Task.sleep(for: .milliseconds(30))
            if !popup.isLoading, try await popup.evaluateJavaScript("document.querySelector('form button')?.disabled") as? Bool == false { break }
        }
        let detected = try await popup.evaluateJavaScript("Array.from(document.querySelectorAll('section button'), button => button.textContent).join(',')")
        guard detected as? String == "example.org" else {
            print("Server detection failed", detected as Any, popup.url as Any, context.errors)
            exit(1)
        }
        for badHost in ["user@example.org", "https://example.org/anything", "http://example.org", "example.org?x=y"] {
            let result = try await popup.callAsyncJavaScript("return homeDomain(input) === null", arguments: ["input": badHost], in: nil, contentWorld: .page)
            precondition(result as? Bool == true)
        }
        try await popup.evaluateJavaScript("document.querySelector('section button').click()")
        try await waitForSave(popup)
        try await check(post, html, target.replacingOccurrences(of: "mastodon.social", with: "example.org"))
        try await popup.evaluateJavaScript("document.querySelector('#enabled').click(); document.querySelector('form').requestSubmit()")
        try await waitForSave(popup)
        try await check(post, html, nil)
    }

    static func waitForSave(_ popup: WKWebView) async throws {
        for _ in 0..<100 {
            try await Task.sleep(for: .milliseconds(20))
            if let label = try await popup.evaluateJavaScript("document.querySelector('output').value") as? String, !label.isEmpty {
                return
            }
        }
        print("Save timed out")
        exit(1)
    }
}
