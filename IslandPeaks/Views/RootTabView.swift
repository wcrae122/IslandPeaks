import SwiftUI

struct RootTabView: View {
    @State private var selection: AppTab

    init() {
        _selection = State(initialValue: DemoLaunch.tab)
    }

    var body: some View {
        TabView(selection: $selection) {
            Tab("探索", systemImage: "sun.horizon.fill", value: AppTab.explore) {
                NavigationStack { ExploreView() }
            }

            Tab("山岳", systemImage: "mountain.2.fill", value: AppTab.peaks) {
                PeaksView()
            }

            Tab("寫真", systemImage: "photo.on.rectangle.angled", value: AppTab.gallery) {
                NavigationStack { GalleryView() }
            }

            Tab("行前", systemImage: "backpack.fill", value: AppTab.basecamp) {
                NavigationStack { BasecampView() }
            }

            Tab("完登", systemImage: "checkmark.seal.fill", value: AppTab.journal) {
                NavigationStack { JournalView() }
            }
        }
        .tabViewStyle(.sidebarAdaptable)
        .tint(Palette.moss)
    }
}

#Preview {
    RootTabView()
        .environment(MountainStore(defaults: UserDefaults(suiteName: "preview.islandpeaks")!, seedDemo: true))
}
