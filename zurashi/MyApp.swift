import SwiftUI
import CoreText
#if os(iOS)
import UIKit

final class DeviceOrientationDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        // iPhone remains portrait. All iPad orientations support rotation
        // and window resizing; the SwiftUI layout responds to the window.
        if window?.traitCollection.userInterfaceIdiom == .pad || UIDevice.current.userInterfaceIdiom == .pad {
            return .all
        }
        return .portrait
    }
}
#endif

extension Font {
    static func lubri(_ size: CGFloat, relativeTo style: TextStyle = .body) -> Font {
        .custom("WDXLLubrifontJPN-Regular", size: size, relativeTo: style)
    }
}

@main struct MyApp: App {
    @AppStorage(GameLanguage.storageKey) private var language: GameLanguage = .systemDefault
    #if os(iOS)
    @UIApplicationDelegateAdaptor(DeviceOrientationDelegate.self) private var orientationDelegate
    #endif
    init() {
        let name = "WDXLLubrifontJPN-Regular"
        if let url = Bundle.main.url(forResource:name,withExtension:"ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        #if os(iOS)
        if let title = UIFont(name:name,size:34), let small = UIFont(name:name,size:18) {
            UINavigationBar.appearance().largeTitleTextAttributes = [.font:title]
            UINavigationBar.appearance().titleTextAttributes = [.font:small]
        }
        #endif
    }
    var body: some Scene {
        WindowGroup {
            ContentView().font(.lubri(18)).environment(\.locale,language.locale)
        }
    }
}
