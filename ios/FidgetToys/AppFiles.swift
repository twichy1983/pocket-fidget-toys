import Foundation
import WebKit

/// Hands the page its files from inside the app, so nothing is loaded from the internet.
final class AppFiles: NSObject, WKURLSchemeHandler {
    static let scheme = "fidget"
    static let start = URL(string: "fidget://app/index.html")!

    private let folder = Bundle.main.bundleURL.appendingPathComponent("Web", isDirectory: true)
    private let types = ["html": "text/html; charset=utf-8", "js": "text/javascript; charset=utf-8", "woff2": "font/woff2"]

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        guard let url = task.request.url,
              let data = try? Data(contentsOf: folder.appendingPathComponent(url.path)),
              let answer = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [
                  "Content-Type": types[url.pathExtension] ?? "application/octet-stream",
                  "Content-Length": String(data.count)
              ])
        else {
            task.didFailWithError(URLError(.fileDoesNotExist))
            return
        }
        task.didReceive(answer)
        task.didReceive(data)
        task.didFinish()
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) {}
}

/// A second copy of the player's scores, colors and paint, because iOS may clear what a page has saved.
enum SavedCopy {
    private static var file: URL? {
        try? FileManager.default
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appendingPathComponent("saved.json")
    }

    static func read() -> [String: String]? {
        guard let file, let data = try? Data(contentsOf: file) else { return nil }
        return try? JSONDecoder().decode([String: String].self, from: data)
    }

    static func write(_ saved: [String: String]) {
        guard !saved.isEmpty, let file, let data = try? JSONEncoder().encode(saved) else { return }
        try? data.write(to: file, options: .atomic)
    }
}
