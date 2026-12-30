import SwiftUI

struct ExploreView: View {
    @Environment(MountainStore.self) private var store
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    @State private var heroScale: CGFloat = 1.0
    @State private var appeared = false

    private var heroHeight: CGFloat {
        horizontalSizeClass == .regular ? 540 : 476
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 26) {
                    hero
                    VStack(spacing: 26) {
                        progressStrip
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 16)
                            .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.08), value: appeared)
                        featuredSection
                            .id("featured")
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 16)
                            .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.16), value: appeared)
                        communitySection
                            .id("community")
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 16)
                            .animation(.spring(response: 0.65, dampingFraction: 0.85).delay(0.24), value: appeared)
                        footerNote
                    }
                    .padding(.horizontal, 20)
                    .frame(maxWidth: 860)
                    .frame(maxWidth: .infinity)
                }
                .padding(.bottom, 32)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background.ignoresSafeArea())
            .onAppear {
                withAnimation(.easeInOut(duration: 9).repeatForever(autoreverses: true)) {
                    heroScale = 1.1
                }
                withAnimation(.spring(response: 0.7, dampingFraction: 0.86)) {
                    appeared = true
                }
                if let anchor = DemoLaunch.scrollAnchor, anchor == "featured" || anchor == "community" {
                    for delay in [0.8, 1.9] {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                proxy.scrollTo(anchor, anchor: .top)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("島峰誌")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Mountain.self) { mountain in
            MountainDetailView(mountain: mountain)
        }
    }

    // MARK: - Hero

    private var hero: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                Image("yushan-hero")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .scaleEffect(heroScale)
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.42), .black.opacity(0.06), .black.opacity(0.74)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .top) {
                        Label("VOL. 01 · 台灣山岳誌", systemImage: "book.closed.fill")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .tracking(0.6)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 7)
                            .background(.black.opacity(0.32), in: Capsule())
                        Spacer(minLength: 8)
                        HStack(spacing: 6) {
                            Image(systemName: "sun.max.fill")
                                .foregroundStyle(Palette.gold)
                                .symbolEffect(.pulse, options: .repeating)
                            Text("3,952 m")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                        }
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(.black.opacity(0.32), in: Capsule())
                    }

                    Spacer(minLength: 12)

                    Text("島峰誌")
                        .font(.system(size: 58, weight: .heavy, design: .serif))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.35), radius: 12, x: 0, y: 5)
                    Text("把台灣的山，收進口袋裡。")
                        .font(.system(size: 21, weight: .semibold, design: .serif))
                        .foregroundStyle(.white.opacity(0.95))
                        .padding(.top, 4)

                    HStack(spacing: 12) {
                        NavigationLink(value: MountainCatalog.yushan) {
                            HStack(spacing: 7) {
                                Text("從玉山出發")
                                    .font(.subheadline.weight(.bold))
                                Image(systemName: "arrow.right")
                                    .font(.caption.weight(.bold))
                            }
                            .foregroundStyle(Color(hex: "10251E"))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 11)
                            .background(Palette.gold, in: Capsule())
                        }
                        .buttonStyle(.plain)

                        NavigationLink(value: MountainCatalog.shimen) {
                            HStack(spacing: 6) {
                                Image(systemName: "figure.walk")
                                Text("先走一座親子級")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 11)
                            .background(.white.opacity(0.16), in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.34), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 16)
                }
                .padding(20)
            }
        }
        .frame(height: heroHeight)
        .frame(maxWidth: 900)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 34,
                bottomTrailingRadius: 34,
                topTrailingRadius: 0,
                style: .continuous
            )
        )
        .shadow(color: Color.black.opacity(0.16), radius: 18, x: 0, y: 10)
        .padding(.bottom, 2)
    }

    // MARK: - Progress

    private var progressStrip: some View {
        HStack(spacing: 14) {
            ZStack {
                ProgressRing(progress: store.progress, size: 60, lineWidth: 7)
                Text("\(Int((store.progress * 100).rounded()))%")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundStyle(Palette.ink)
                    .contentTransition(.numericText())
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("我的完登手札")
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                    Text(store.rank.title)
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(Palette.moss)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Palette.moss.opacity(0.12), in: Capsule())
                }
                Text("已完登 \(store.summitedCount) / \(MountainCatalog.all.count) 座")
                    .font(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                    .contentTransition(.numericText())
            }
            Spacer(minLength: 4)
            Image(systemName: store.rank.symbol)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Palette.moss)
                .symbolEffect(.bounce, value: store.summitedCount)
        }
        .cardStyle(padding: 14, radius: 24)
    }

    // MARK: - Featured carousel (ScrollView + scrollTargetBehavior(.paging))

    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "編輯精選", symbol: "sparkles")

            ScrollView(.horizontal) {
                LazyHStack(spacing: 0) {
                    ForEach(MountainCatalog.featured) { mountain in
                        NavigationLink(value: mountain) {
                            FeatureCard(mountain: mountain, isSummited: store.isSummited(mountain))
                        }
                        .buttonStyle(.plain)
                        .containerRelativeFrame(.horizontal)
                        .padding(.horizontal, 2)
                        .scrollTransition(.animated) { content, phase in
                            content
                                .scaleEffect(phase.isIdentity ? 1 : 0.94)
                                .opacity(phase.isIdentity ? 1 : 0.72)
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollIndicators(.hidden)
            .frame(height: 392)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Community strip (AsyncImage)

    private var communitySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "山友鏡頭", symbol: "camera.fill")
            ScrollView(.horizontal) {
                LazyHStack(spacing: 12) {
                    ForEach(GuideCatalog.communityPosts) { post in
                        CommunityCard(post: post)
                    }
                }
                .padding(.horizontal, 2)
                .padding(.bottom, 6)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var footerNote: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: "leaf.fill")
                .font(.caption2)
                .foregroundStyle(Palette.moss)
                .padding(.top, 1)
            Text("照片：Wikimedia Commons（CC BY / CC BY-SA / CC0）· 音效：Kenney（CC0）· 完整授權見 CREDITS.md")
                .font(.caption2)
                .foregroundStyle(Palette.inkTertiary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 2)
    }
}

// MARK: - Featured card

private struct FeatureCard: View {
    let mountain: Mountain
    let isSummited: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomLeading) {
                Image(mountain.coverAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()

                LinearGradient(
                    colors: [.black.opacity(0.34), .clear, .black.opacity(0.84)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top) {
                        Label("\(mountain.range.name) · \(mountain.badge)", systemImage: mountain.range.symbol)
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.32), in: Capsule())
                        Spacer(minLength: 8)
                        if isSummited {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.title3)
                                .foregroundStyle(Palette.gold)
                                .padding(7)
                                .background(.black.opacity(0.32), in: Circle())
                                .transition(.scale.combined(with: .opacity))
                        }
                    }

                    Spacer(minLength: 8)

                    Text(mountain.name)
                        .font(.system(size: 33, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                    Text(mountain.englishName.uppercased())
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.4)
                        .foregroundStyle(.white.opacity(0.78))

                    HStack(spacing: 12) {
                        Label(mountain.daysText, systemImage: "calendar")
                        Label(mountain.distanceText, systemImage: "point.topleft.down.to.point.bottomright.curvepath.fill")
                        Text(mountain.difficultyStars)
                            .foregroundStyle(Palette.gold)
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.top, 2)

                    HStack(alignment: .bottom, spacing: 12) {
                        Text(mountain.tagline)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white.opacity(0.9))
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Image(systemName: "arrow.up.right")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(Color(hex: "10251E"))
                            .frame(width: 42, height: 42)
                            .background(.white, in: Circle())
                    }
                    .padding(.top, 2)
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
        .frame(height: 388)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.16), radius: 16, x: 0, y: 9)
    }
}
