import SwiftUI

struct MountainDetailView: View {
    @Environment(MountainStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    let mountain: Mountain

    @State private var photoIndex: Int
    @State private var look: PhotoLook
    @State private var showBurst = false
    @State private var summitBurst = 0
    @State private var showBookReader: Bool

    init(mountain: Mountain) {
        self.mountain = mountain
        let lastIndex = max(mountain.gallery.count - 1, 0)
        _photoIndex = State(initialValue: min(max(DemoLaunch.photoIndex ?? 0, 0), lastIndex))
        _look = State(initialValue: DemoLaunch.photoLook)
        _showBookReader = State(initialValue: DemoLaunch.has("-demoBook"))
    }

    private var isSummited: Bool {
        store.isSummited(mountain)
    }

    private var photoHeight: CGFloat {
        horizontalSizeClass == .regular ? 440 : 330
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 22) {
                    gallerySection
                    identitySection
                    summitButton
                    storySection.id("story")
                    highlightsSection
                    routeSection.id("route")
                    infoSection.id("info")
                    wikiLink
                    creditsSection.id("credits")
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 40)
                .frame(maxWidth: 760)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background.ignoresSafeArea())
            .onAppear {
                guard let anchor = DemoLaunch.scrollAnchor, anchor != "top" else { return }
                // 第一次捲動後 LazyVGrid 可能還在排版，1.1 秒後再對齊一次，展示截圖才會準確落在錨點。
                for delay in [0.8, 1.9] {
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            proxy.scrollTo(anchor, anchor: .top)
                        }
                    }
                }
            }
        }
        .navigationTitle(mountain.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: mountain.shareText) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("分享 \(mountain.name)")
            }
        }
        .fullScreenCover(isPresented: $showBookReader) {
            BookReaderView(mountain: mountain, initialPage: photoIndex, look: look)
        }
    }

    // MARK: - Gallery

    private var gallerySection: some View {
        VStack(spacing: 12) {
            TabView(selection: $photoIndex) {
                ForEach(Array(mountain.gallery.enumerated()), id: \.element.id) { index, photo in
                    GeometryReader { geo in
                        ZStack(alignment: .bottomLeading) {
                            Image(photo.id)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .modifier(PhotoLookModifier(look: look))
                                .animation(.easeInOut(duration: 0.35), value: look)

                            LinearGradient(
                                colors: [.black.opacity(0.28), .clear, .black.opacity(0.78)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .allowsHitTesting(false)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(photo.caption)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(2)
                                Text("攝影：\(photo.credit) · \(photo.license)")
                                    .font(.caption2)
                                    .foregroundStyle(.white.opacity(0.82))
                                    .lineLimit(1)
                            }
                            .padding(16)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                    .overlay(alignment: .topTrailing) {
                        Text("\(index + 1) / \(mountain.gallery.count)")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.38), in: Capsule())
                            .padding(12)
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: photoHeight)
            .overlay(alignment: .topLeading) {
                Button {
                    SoundPlayer.shared.play(.tap)
                    showBookReader = true
                } label: {
                    Label("翻書模式", systemImage: "book.pages.fill")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(.black.opacity(0.4), in: Capsule())
                        .overlay(Capsule().stroke(.white.opacity(0.26), lineWidth: 1))
                }
                .buttonStyle(.plain)
                .padding(12)
                .accessibilityLabel("以翻書模式看 \(mountain.name) 的照片")
            }

            HStack(spacing: 8) {
                ForEach(mountain.gallery.indices, id: \.self) { index in
                    Button {
                        SoundPlayer.shared.play(.pick)
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            photoIndex = index
                        }
                    } label: {
                        Capsule(style: .continuous)
                            .fill(index == photoIndex ? Palette.moss : Palette.line)
                            .frame(width: index == photoIndex ? 26 : 8, height: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("第 \(index + 1) 張照片")
                }
            }
            .padding(.horizontal, 4)

            HStack(spacing: 10) {
                Image(systemName: look.symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Palette.moss)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 24)
                Picker("照片風格", selection: $look) {
                    ForEach(PhotoLook.allCases) { look in
                        Text(look.name).tag(look)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(10)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Palette.line, lineWidth: 1)
            )
            .onChange(of: look) { _, _ in
                SoundPlayer.shared.play(.tap)
            }
        }
    }

    // MARK: - Identity

    private var identitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Label(mountain.range.name, systemImage: mountain.range.symbol)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Palette.moss)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Palette.moss.opacity(0.12), in: Capsule())
                Text(mountain.badge)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Palette.gold.opacity(0.2), in: Capsule())
                Spacer(minLength: 0)
            }

            Text(mountain.name)
                .font(.system(size: 36, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(mountain.elevationText)
                    .font(.system(size: 46, weight: .heavy, design: .rounded))
                    .foregroundStyle(Palette.moss)
                    .contentTransition(.numericText())
                Text("m")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Palette.moss)
                Spacer(minLength: 8)
                Text(mountain.englishName)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Palette.inkSecondary)
                    .multilineTextAlignment(.trailing)
            }

            Text(mountain.tagline)
                .font(.system(size: 20, weight: .semibold, design: .serif))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)

            Text(mountain.summary)
                .font(.body)
                .foregroundStyle(Palette.inkSecondary)
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 10) {
                StatTile(value: mountain.daysText, label: "行程天數", symbol: "calendar")
                StatTile(value: mountain.distanceText, label: "總里程", symbol: "point.topleft.down.to.point.bottomright.curvepath.fill")
                StatTile(value: mountain.difficultyText, label: "難度 \(mountain.difficultyStars)", symbol: "figure.hiking")
            }
            .padding(.top, 2)
        }
    }

    // MARK: - Summit button

    private var summitButton: some View {
        Button(action: toggleSummit) {
            HStack(spacing: 12) {
                Image(systemName: isSummited ? "checkmark.seal.fill" : "seal")
                    .font(.title3.weight(.bold))
                    .symbolEffect(.bounce, value: isSummited)
                    .contentTransition(.symbolEffect(.replace))
                Text(isSummited ? "已完登 · 收進完登手札" : "標記為完登")
                    .font(.headline)
                Spacer(minLength: 6)
                Image(systemName: isSummited ? "checkmark" : "arrow.up.right")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(Color.adaptive(light: "FFFFFF", dark: "06231B"))
            .padding(16)
            .frame(maxWidth: .infinity)
            .background(
                LinearGradient(
                    colors: isSummited ? [Palette.gold, Palette.orange] : [Palette.moss, Palette.moss.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 22, style: .continuous)
            )
            .shadow(color: Color.black.opacity(0.14), radius: 14, x: 0, y: 8)
        }
        .buttonStyle(.plain)
        .overlay {
            if showBurst {
                SummitBurst()
                    .id(summitBurst)
                    .transition(.opacity)
            }
        }
        .sensoryFeedback(.success, trigger: isSummited) { _, newValue in
            newValue
        }
        .accessibilityLabel(isSummited ? "取消完登 \(mountain.name)" : "標記 \(mountain.name) 為完登")
    }

    private func toggleSummit() {
        var nowSummited = false
        withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
            nowSummited = store.toggleSummit(mountain)
        }
        if nowSummited {
            SoundPlayer.shared.play(.success)
            showBurst = true
            summitBurst += 1
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.1) {
                withAnimation(.easeOut(duration: 0.25)) {
                    showBurst = false
                }
            }
        } else {
            SoundPlayer.shared.play(.tap)
        }
    }

    // MARK: - Story

    private var storySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "山的故事", symbol: "text.quote")
            ForEach(Array(mountain.story.enumerated()), id: \.offset) { _, paragraph in
                HStack(alignment: .top, spacing: 10) {
                    Circle()
                        .fill(Palette.gold)
                        .frame(width: 6, height: 6)
                        .padding(.top, 8)
                    Text(paragraph)
                        .font(.body)
                        .foregroundStyle(Palette.inkSecondary)
                        .lineSpacing(6)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .cardStyle(padding: 18)
    }

    // MARK: - Highlights

    private var highlightsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "山岳亮點", symbol: "sparkles")
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 148), spacing: 12)], spacing: 12) {
                ForEach(mountain.highlights) { highlight in
                    VStack(alignment: .leading, spacing: 7) {
                        Image(systemName: highlight.symbol)
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(Palette.moss)
                            .symbolEffect(.pulse, options: .repeating)
                        Text(highlight.title)
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Palette.ink)
                        Text(highlight.detail)
                            .font(.caption)
                            .foregroundStyle(Palette.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 106, alignment: .topLeading)
                    .padding(13)
                    .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Palette.line.opacity(0.85), lineWidth: 1)
                    )
                }
            }
        }
        .cardStyle(padding: 18)
    }

    // MARK: - Route timeline

    private var routeSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "路線節點", symbol: "point.topleft.down.to.point.bottomright.curvepath.fill")
            VStack(spacing: 0) {
                ForEach(Array(mountain.route.enumerated()), id: \.element.id) { index, stop in
                    HStack(alignment: .top, spacing: 12) {
                        VStack(spacing: 0) {
                            Text("D\(stop.day)")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(stop.day == 1 ? Palette.moss : Palette.orange, in: Circle())
                            if index < mountain.route.count - 1 {
                                Rectangle()
                                    .fill(Palette.line)
                                    .frame(width: 2)
                                    .frame(maxHeight: .infinity)
                                    .padding(.vertical, 3)
                            }
                        }
                        .frame(width: 32)

                        VStack(alignment: .leading, spacing: 4) {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Text(stop.name)
                                    .font(.system(size: 17, weight: .bold, design: .serif))
                                    .foregroundStyle(Palette.ink)
                                Spacer(minLength: 6)
                                Text(stop.elevation.elevationLabel)
                                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(Palette.moss)
                            }
                            Text(stop.note)
                                .font(.caption)
                                .foregroundStyle(Palette.inkSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.bottom, index < mountain.route.count - 1 ? 16 : 0)
                    }
                }
            }
        }
        .cardStyle(padding: 18)
    }

    // MARK: - Practical info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "行前情報", symbol: "checklist")
            VStack(alignment: .leading, spacing: 14) {
                InfoRow(symbol: "calendar.badge.clock", title: "最佳季節", value: mountain.bestSeason)
                Divider().overlay(Palette.line)
                InfoRow(symbol: "drop.fill", title: "水源", value: mountain.water)
                Divider().overlay(Palette.line)
                InfoRow(symbol: "doc.badge.gearshape", title: "入山／入園", value: mountain.permit)
                Divider().overlay(Palette.line)
                InfoRow(symbol: "mappin.and.ellipse", title: "所在地", value: mountain.location)
                Divider().overlay(Palette.line)
                InfoRow(symbol: mountain.range.symbol, title: "所屬山脈", value: "\(mountain.range.name)（\(mountain.range.englishName)）")
            }
        }
        .cardStyle(padding: 18)
    }

    // MARK: - Wiki link

    private var wikiLink: some View {
        NavigationLink {
            WebGuideView(title: "維基百科・\(mountain.name)", url: mountain.wikiURL)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "globe.asia.australia.fill")
                    .font(.title2)
                    .foregroundStyle(Palette.moss)
                    .symbolEffect(.pulse, options: .repeating)
                Text("在 App 內開啟維基百科")
                    .font(.headline)
                    .foregroundStyle(Palette.ink)
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Palette.inkTertiary)
            }
            .cardStyle(padding: 16, radius: 22)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Credits

    private var creditsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "照片來源", symbol: "camera.fill")
            ForEach(mountain.gallery) { photo in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "photo")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.moss)
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(photo.caption)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(photo.credit) · \(photo.license) · Wikimedia Commons")
                            .font(.caption2)
                            .foregroundStyle(Palette.inkSecondary)
                    }
                }
            }
        }
        .cardStyle(padding: 18)
    }
}

private struct InfoRow: View {
    let symbol: String
    let title: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.moss)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Palette.inkSecondary)
                Text(value)
                    .font(.subheadline)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }
}
