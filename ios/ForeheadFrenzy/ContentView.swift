import SwiftUI
import WebKit

struct ContentView: View {
    @StateObject private var bridge = GameBridge()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            bridge.background.ignoresSafeArea()
            WebView(bridge: bridge)
        }
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
        .onChange(of: scenePhase) { phase in
            if phase == .active { bridge.becameActive() } else { bridge.leftForeground() }
        }
        .onAppear { if scenePhase == .active { bridge.becameActive() } }
    }
}

struct WebView: UIViewRepresentable {
    let bridge: GameBridge

    func makeCoordinator() -> Coordinator { Coordinator(bridge: bridge) }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let script = WKUserScript(source: "window.FF_NATIVE = true;",
                                  injectionTime: .atDocumentStart, forMainFrameOnly: true)
        config.userContentController.addUserScript(script)
        config.userContentController.add(context.coordinator, name: "ff")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = .clear
        web.scrollView.backgroundColor = .clear
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        web.allowsBackForwardNavigationGestures = false
        web.navigationDelegate = context.coordinator
        bridge.webView = web
        context.coordinator.load(web)
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        let bridge: GameBridge
        init(bridge: GameBridge) { self.bridge = bridge }

        func load(_ web: WKWebView) {
            guard let url = Bundle.main.url(forResource: "index", withExtension: "html") else { return }
            web.loadFileURL(url, allowingReadAccessTo: Bundle.main.bundleURL)
        }

        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            decisionHandler(navigationAction.request.url?.isFileURL == true ? .allow : .cancel)
        }

        func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
            bridge.pageRestarted()
            load(webView)
        }

        func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let dict = message.body as? [String: Any] else { return }
            if let bg = dict["bg"] as? String { bridge.setBackground(hex: bg) }
            if let buzz = dict["buzz"] as? String { bridge.buzz(buzz) }
            if let awake = dict["awake"] as? Bool { bridge.setAwake(awake) }
        }
    }
}
