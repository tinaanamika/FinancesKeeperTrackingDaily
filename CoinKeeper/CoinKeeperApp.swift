import SwiftUI

@main
struct CoinKeeperApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var launchManager = LaunchManager()
    @StateObject private var themeManager = ThemeManager()
    
    var body: some Scene {
        WindowGroup {
            Group {
                if launchManager.showCanvas {
                    if let path = launchManager.resourcePath {
                        RemoteContentView(source: path)
                    }
                } else if launchManager.isLoading {
                    ZStack {
                        Color.black.edgesIgnoringSafeArea(.all)
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.5)
                    }
                } else {
                    MainTabView(themeManager: themeManager)
                        .preferredColorScheme(themeManager.currentTheme.colorScheme)
                }
            }
        }
    }
}
