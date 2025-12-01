import SwiftUI
import WebKit

struct RemoteContentView: View {
    let source: String
    @State private var isContentReady: Bool = false
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            WebPresenter(address: source, isReady: $isContentReady)
                .opacity(isContentReady ? 1 : 0)
                .edgesIgnoringSafeArea(.all)
            
            if !isContentReady {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
            }
        }
        .statusBar(hidden: true)
        .onAppear {
            AppDelegate.orientationLock = .all
            UIViewController.attemptRotationToDeviceOrientation()
        }
    }
}

struct WebPresenter: UIViewRepresentable {
    let address: String
    @Binding var isReady: Bool
    
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        
        let browserView = WKWebView(frame: .zero, configuration: config)
        browserView.navigationDelegate = context.coordinator
        browserView.scrollView.contentInsetAdjustmentBehavior = .never
        
        if let target = URL(string: address) {
            let req = URLRequest(url: target)
            browserView.load(req)
        }
        
        return browserView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, WKNavigationDelegate {
        var parent: WebPresenter
        
        init(parent: WebPresenter) {
            self.parent = parent
        }
        
        func webView(_ browserView: WKWebView, didFinish navigation: WKNavigation!) {
            DispatchQueue.main.async {
                self.parent.isReady = true
            }
        }
    }
}
