import SwiftUI
import WebKit

/// iOS 26 起可以直接用 SwiftUI 原生的 `WebView(url:)`；
/// 部署目標是 iOS 18，所以較舊的系統會退回 `WKWebView` 的 UIViewRepresentable 包裝。
struct WebGuideView: View {
    let title: String
    let url: URL

    var body: some View {
        Group {
            if #available(iOS 26.0, *) {
                WebView(url: url)
            } else {
                LegacyWebView(url: url)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Link(destination: url) {
                    Image(systemName: "safari")
                }
                .accessibilityLabel("在 Safari 開啟")
            }
        }
    }
}

struct LegacyWebView: UIViewRepresentable {
    let url: URL

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        // 這個頁面的 URL 在推入後不會變，不需要重新載入。
    }
}
