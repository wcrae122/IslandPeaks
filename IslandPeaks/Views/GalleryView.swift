import SwiftUI

struct GalleryView: View {
    @Environment(MountainStore.self) private var store

    @State private var selectedRange: MountainRange? = DemoLaunch.rangeFilter
    @State private var appeared = false

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 12)]

    private var filtered: [Mountain] {
        HikePlanner.filter(query: "", range: selectedRange)
    }

    private var countText: String {
        if let selectedRange {
            return "\(selectedRange.name) · \(filtered.count) 張照片"
        }
        return "全部山岳 · \(filtered.count) 張照片"
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14, pinnedViews: [.sectionHeaders]) {
                    header
                        .padding(.horizontal, 20)
                        .padding(.top, 6)

                    Section {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Array(filtered.enumerated()), id: \.element.id) { index, mountain in
                                NavigationLink(value: mountain) {
                                    PhotoTile(mountain: mountain, isSummited: store.isSummited(mountain))
                                }
                                .buttonStyle(.plain)
                                .opacity(appeared ? 1 : 0)
                                .offset(y: appeared ? 0 : 18)
                                .animation(
                                    .spring(response: 0.6, dampingFraction: 0.84).delay(Double(index) * 0.045),
                                    value: appeared
                                )
                                .scrollTransition(.animated) { content, phase in
                                    content
                                        .scaleEffect(phase.isIdentity ? 1 : 0.93)
                                        .opacity(phase.isIdentity ? 1 : 0.66)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                        .animation(.snappy(duration: 0.3), value: selectedRange)

                        // 非 lazy 的錨點：展示模式要捲到照片牆底部時，LazyVGrid 的 cell 才不會還沒生成。
                        Color.clear
                            .frame(height: 1)
                            .id("galleryBottom")
                            .padding(.bottom, 38)
                    } header: {
                        pinnedHeader
                    }
                }
                .frame(maxWidth: 980)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background.ignoresSafeArea())
            .onAppear {
                withAnimation(.spring(response: 0.65, dampingFraction: 0.85)) {
                    appeared = true
                }
                guard DemoLaunch.scrollAnchor == "gallery" else { return }
                for delay in [0.8, 1.9] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo("galleryBottom", anchor: .bottom)
                        }
                    }
                }
            }
        }
        .navigationTitle("山岳寫真")
        .navigationDestination(for: Mountain.self) { mountain in
            MountainDetailView(mountain: mountain)
        }
    }

    /// LazyVStack(pinnedViews: [.sectionHeaders]) 的 header：往下滑照片牆時，篩選列會固定在上方。
    private var pinnedHeader: some View {
        VStack(spacing: 10) {
            RangeChipBar(selection: $selectedRange)

            HStack(spacing: 6) {
                Image(systemName: "camera.fill")
                    .font(.caption)
                    .foregroundStyle(Palette.moss)
                Text(countText)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.inkSecondary)
                    .contentTransition(.numericText())
                Spacer()
                Label("格子照片牆", systemImage: "square.grid.3x3.fill")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Palette.inkTertiary)
            }
            .padding(.horizontal, 20)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.ultraThinMaterial)
    }

    private var header: some View {
        Text("把十座山，掛在牆上。")
            .font(.system(size: 27, weight: .bold, design: .serif))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
