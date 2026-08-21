import SwiftUI
import WebKit

struct CesiumArtView: UIViewRepresentable {
    enum Mode: Equatable {
        case track(WalkSession)
        case gallery([WalkSession])
    }

    let mode: Mode

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = true
        configuration.userContentController.add(context.coordinator, name: "bridge")

        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = UIColor(red: 0.02, green: 0.03, blue: 0.06, alpha: 1)
        webView.scrollView.isScrollEnabled = false
        webView.navigationDelegate = context.coordinator
        context.coordinator.webView = webView

        if let url = Bundle.main.url(forResource: "cesium-viewer", withExtension: "html", subdirectory: "Resources")
            ?? Bundle.main.url(forResource: "cesium-viewer", withExtension: "html") {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }

        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        guard context.coordinator.isReady else {
            context.coordinator.pendingMode = mode
            return
        }
        context.coordinator.render(mode, in: webView)
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var webView: WKWebView?
        var isReady = false
        var pendingMode: Mode?

        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard message.name == "bridge" else { return }
            isReady = true
            if let pendingMode, let webView {
                render(pendingMode, in: webView)
                self.pendingMode = nil
            }
        }

        func render(_ mode: Mode, in webView: WKWebView) {
            switch mode {
            case .track(let session):
                send(session.cesiumPayload, function: "renderTrack", in: webView)
            case .gallery(let sessions):
                let payload = sessions.map { session -> [String: Any] in
                    [
                        "id": session.id.uuidString,
                        "coordinates": session.coordinatesForCesium
                    ]
                }
                send(payload, function: "renderGallery", in: webView)
            }
        }

        private func send(_ payload: Any, function: String, in webView: WKWebView) {
            guard
                let data = try? JSONSerialization.data(withJSONObject: payload),
                let json = String(data: data, encoding: .utf8)
            else { return }

            let script = "window.\(function)(\(json));"
            webView.evaluateJavaScript(script)
        }
    }
}
