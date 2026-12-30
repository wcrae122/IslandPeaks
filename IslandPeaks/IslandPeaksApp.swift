import SwiftUI

@main
struct IslandPeaksApp: App {
    @State private var store = MountainStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(store)
                .tint(Palette.moss)
        }
    }
}
