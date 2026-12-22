import SwiftUI

@main
struct TrimScoutApp: App {
    @State private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            ContentView(store: store)
                .preferredColorScheme(.dark)
                .tint(.iosBlue)
                .task {
                    Haptics.shared.prepareAll()
                    await store.loadInitialCatalog()
                }
        }
    }
}
