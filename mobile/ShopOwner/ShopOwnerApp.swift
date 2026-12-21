import SwiftUI

@main
struct ShopOwnerApp: App {
    @State private var store = Store()
    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(store.config.accent)
        }
    }
}
