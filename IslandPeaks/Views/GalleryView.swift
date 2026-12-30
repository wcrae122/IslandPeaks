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
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header
                    .padding(.horizontal, 20)
                    .padding(.top, 6)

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
                .padding(.bottom, 38)
                .animation(.snappy(duration: 0.3), value: selectedRange)
            }
            .frame(maxWidth: 980)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background.ignoresSafeArea())
        .navigationTitle("山岳寫真")
        .navigationDestination(for: Mountain.self) { mountain in
            MountainDetailView(mountain: mountain)
        }
        .onAppear {
            withAnimation(.spring(response: 0.65, dampingFraction: 0.85)) {
                appeared = true
            }
        }
    }

    private var header: some View {
        Text("把十座山，掛在牆上。")
            .font(.system(size: 27, weight: .bold, design: .serif))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
