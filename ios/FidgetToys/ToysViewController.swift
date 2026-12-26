import CoreHaptics
import UIKit
import WebKit
import os

/// The whole app: the toys, edge to edge, with the iPhone's vibration, motion sensor and share sheet connected to them.
/// The toys themselves are in Web/index.html, and Web/native.js is the other end of everything here.
final class ToysViewController: UIViewController, WKNavigationDelegate, WKScriptMessageHandler {
    private let haptics = Haptics()
    private let motion = Motion()
    private let log = Logger(subsystem: "FidgetToys", category: "toys")
    private var webView: WKWebView!

    // More room for the toys, and a swipe near the edge of the screen plays with them before it leaves the app.
    override var prefersStatusBarHidden: Bool { true }
    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { .all }

    override func loadView() {
        let setup = WKWebViewConfiguration()
        setup.setURLSchemeHandler(AppFiles(), forURLScheme: AppFiles.scheme)
        setup.mediaTypesRequiringUserActionForPlayback = []
        setup.preferences.isTextInteractionEnabled = false
        setup.userContentController.add(self, name: "fidget")
        setup.userContentController.addUserScript(
            WKUserScript(source: "window.NATIVE=\(factsForThePage())", injectionTime: .atDocumentStart, forMainFrameOnly: true))

        webView = WKWebView(frame: .zero, configuration: setup)
        webView.navigationDelegate = self
        webView.allowsLinkPreview = false
        webView.isOpaque = false
        webView.backgroundColor = UIColor(named: "LaunchBackground")
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.scrollView.bounces = false
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        #if DEBUG
        webView.isInspectable = true
        #endif
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        motion.moved = { [weak self] x, y, z, done in
            guard let page = self?.webView else { return done() }
            page.evaluateJavaScript("nativeMotion(\(x),\(y),\(z))") { _, _ in done() }
        }
        load()
    }

    private func load() {
        motion.reset()
        webView.load(URLRequest(url: AppFiles.start))
    }

    private func factsForThePage() -> String {
        var facts: [String: Any] = [
            "haptics": CHHapticEngine.capabilitiesForHardware().supportsHaptics
        ]
        // Launch with "-toy globe" to open on one toy. The App Store pictures are made this way.
        if let toy = UserDefaults.standard.string(forKey: "toy") { facts["toy"] = toy }
        if let saved = SavedCopy.read() { facts["saved"] = saved }
        guard let data = try? JSONSerialization.data(withJSONObject: facts) else { return "{}" }
        return String(decoding: data, as: UTF8.self)
    }

    // MARK: Messages from native.js

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let body = message.body as? [String: Any] else { return }
        if let lengths = body["buzz"] as? [Double] { haptics.play(lengths) }
        if let wanted = body["tilts"] as? Bool { motion.setWanted(wanted) }
        if let saved = body["save"] as? [String: String] { SavedCopy.write(saved) }
        if let what = body["share"] as? [String: String] { share(what) }
        if let text = body["copy"] as? String { UIPasteboard.general.string = text }
        if let toy = body["ready"] as? String { log.notice("TOYS READY \(toy, privacy: .public)") }
        if let problem = body["error"] as? String { log.error("TOYS ERROR \(problem, privacy: .public)") }
    }

    private func share(_ what: [String: String]) {
        var items: [Any] = []
        if let text = what["text"], !text.isEmpty { items.append(text) }
        if let link = what["url"], let url = URL(string: link) { items.append(url) }
        guard !items.isEmpty, presentedViewController == nil else { return }
        let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        // An iPad shows it as a bubble, which needs a place to point at: the gear.
        if let bubble = sheet.popoverPresentationController {
            bubble.sourceView = view
            bubble.sourceRect = CGRect(x: view.bounds.maxX - view.safeAreaInsets.right - 42, y: view.safeAreaInsets.top + 38, width: 1, height: 1)
        }
        present(sheet, animated: true)
    }

    // MARK: The page

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        // Lets a real keyboard on an iPad play the keyboard and the piano straight away.
        webView.becomeFirstResponder()
    }

    /// Only the app's own page opens here. A link to anywhere else opens in Safari or the app it belongs to.
    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url, url.scheme != AppFiles.scheme, url.scheme != "about" else { return .allow }
        _ = await UIApplication.shared.open(url)
        return .cancel
    }

    /// iOS can stop the page while the app is in the background. Bring the toys back instead of showing an empty screen.
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        load()
    }
}
