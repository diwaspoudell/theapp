import SwiftUI

@main
struct ShopOwnerApp: App {
    /// Shared with Siri App Intents — one store, one truth.
    @State private var store = Store.shared
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(store.config.accent)
        }
    }
}
