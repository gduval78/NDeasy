import SwiftUI

@main
struct NDeasyApp: App {
    // Forces Bundle.main swizzling (LanguageBundle) before any UI renders.
    private let languageManager = LanguageManager.shared

    init() {
        _ = languageManager
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .id(languageManager.selectedCode)
                .environment(\.locale, languageManager.currentLocale)
                .environment(languageManager)
        }
    }
}
