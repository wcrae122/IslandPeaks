import SwiftUI

struct PeaksView: View {
    @Environment(MountainStore.self) private var store

    @State private var path: NavigationPath
    @State private var query: String
    @State private var selectedRange: MountainRange?

    init() {
        var initialPath = NavigationPath()
        if let mountain = DemoLaunch.detailMountain {
            initialPath.append(mountain)
        }
        _path = State(initialValue: initialPath)
        _query = State(initialValue: DemoLaunch.searchText)
        _selectedRange = State(initialValue: DemoLaunch.rangeFilter)
    }

    private var filtered: [Mountain] {
        HikePlanner.filter(query: query, range: selectedRange)
    }

    private var isSearching: Bool {
        !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var summaryText: String {
        if filtered.isEmpty { return "沒有符合條件的山岳" }
        if isSearching || selectedRange != nil {
            return "找到 \(filtered.count) 座山岳"
        }
        return "\(MountainCatalog.all.count) 座山岳 · \(MountainCatalog.ranges.count) 條山脈"
    }

    var body: some View {
        NavigationStack(path: $path) {
            VStack(spacing: 0) {
                RangeChipBar(selection: $selectedRange)
                    .padding(.top, 4)

                HStack {
                    Text(summaryText)
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Palette.inkSecondary)
                        .contentTransition(.numericText())
                    Spacer()
                    if selectedRange != nil || isSearching {
                        Button("清除篩選") {
                            SoundPlayer.shared.play(.tap)
                            withAnimation(.snappy(duration: 0.3)) {
                                selectedRange = nil
                                query = ""
                            }
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.moss)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 4)

                if filtered.isEmpty {
                    emptyState
                } else {
                    mountainList
                }
            }
            .background(Palette.background.ignoresSafeArea())
            .navigationTitle("山岳圖鑑")
            .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "搜尋山名、山脈或地點")
            .navigationDestination(for: Mountain.self) { mountain in
                MountainDetailView(mountain: mountain)
            }
        }
    }

    private var mountainList: some View {
        List {
            if isSearching {
                ForEach(filtered) { mountain in
                    row(mountain)
                }
            } else {
                ForEach(MountainRange.allCases) { range in
                    let items = filtered.filter { $0.range == range }
                    if !items.isEmpty {
                        Section {
                            ForEach(items) { mountain in
                                row(mountain)
                            }
                        } header: {
                            pinnedHeader(for: range, count: items.count)
                        }
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Palette.background)
        .animation(.snappy(duration: 0.3), value: selectedRange)
    }

    private func row(_ mountain: Mountain) -> some View {
        NavigationLink(value: mountain) {
            MountainRow(mountain: mountain, isSummited: store.isSummited(mountain))
        }
        .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
    }

    private func pinnedHeader(for range: MountainRange, count: Int) -> some View {
        HStack(spacing: 8) {
            Image(systemName: range.symbol)
                .font(.caption.weight(.bold))
                .foregroundStyle(Palette.moss)
            Text(range.name)
                .font(.system(size: 16, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Text(range.englishName.uppercased())
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(1.0)
                .foregroundStyle(Palette.inkTertiary)
                .lineLimit(1)
            Spacer(minLength: 8)
            Text("\(count) 座")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Palette.inkSecondary)
        }
        .textCase(nil)
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "mountain.2.fill")
                .font(.system(size: 46, weight: .semibold))
                .foregroundStyle(Palette.moss.opacity(0.7))
                .symbolEffect(.pulse, options: .repeating)
            Text("找不到這座山")
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Button("清除搜尋與篩選") {
                SoundPlayer.shared.play(.tap)
                withAnimation(.snappy(duration: 0.3)) {
                    query = ""
                    selectedRange = nil
                }
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.adaptive(light: "FFFFFF", dark: "06231B"))
            .padding(.horizontal, 20)
            .padding(.vertical, 11)
            .background(Palette.moss, in: Capsule())
            .padding(.top, 4)
            Spacer()
            Spacer()
        }
        .padding(.horizontal, 32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
