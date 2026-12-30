import SwiftUI

struct JournalView: View {
    @Environment(MountainStore.self) private var store

    @State private var ringProgress: Double = 0
    @State private var showBanner = false

    private let stampColumns = [GridItem(.adaptive(minimum: 94), spacing: 14)]

    private var allDone: Bool {
        store.isAllCompleted
    }

    private var nextMountain: Mountain? {
        HikePlanner.recommendedNext(from: store.summitedIDs)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                if showBanner && allDone {
                    completionBanner
                        .transition(.scale(scale: 0.86).combined(with: .opacity))
                }

                progressCard
                statsRow

                if let nextMountain {
                    nextCard(nextMountain)
                }

                stampSection

                Text("把十座山收藏起來，就是一本屬於你的島峰誌。")
                    .font(.caption)
                    .foregroundStyle(Palette.inkTertiary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 2)
            }
            .padding(.horizontal, 20)
            .padding(.top, 6)
            .padding(.bottom, 36)
            .frame(maxWidth: 860)
            .frame(maxWidth: .infinity)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background.ignoresSafeArea())
        .navigationTitle("完登手札")
        .navigationDestination(for: Mountain.self) { mountain in
            MountainDetailView(mountain: mountain)
        }
        .onAppear {
            ringProgress = store.progress
            if allDone {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.76)) {
                        showBanner = true
                    }
                }
            }
        }
        .onChange(of: store.summitedCount) { _, _ in
            withAnimation(.spring(response: 0.8, dampingFraction: 0.82)) {
                ringProgress = store.progress
            }
            if allDone {
                withAnimation(.spring(response: 0.55, dampingFraction: 0.76)) {
                    showBanner = true
                }
            } else {
                showBanner = false
            }
        }
    }

    // MARK: - Completion banner

    private var completionBanner: some View {
        HStack(spacing: 14) {
            Image(systemName: "trophy.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(Palette.gold)
                .symbolEffect(.pulse, options: .repeating)
            VStack(alignment: .leading, spacing: 3) {
                Text("完登成就達成！")
                    .font(.system(size: 21, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                Text("十座山岳全部收藏，你已經是島峰傳說了。")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.86))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(
            LinearGradient(
                colors: [Color(hex: "1E6B58"), Color(hex: "2E8C73")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .shadow(color: Color(hex: "1E6B58").opacity(0.28), radius: 14, x: 0, y: 8)
    }

    // MARK: - Progress card

    private var progressCard: some View {
        HStack(spacing: 18) {
            ZStack {
                ProgressRing(progress: ringProgress, size: 118, lineWidth: 12)
                VStack(spacing: 0) {
                    Text("\(store.summitedCount)")
                        .font(.system(size: 34, weight: .heavy, design: .rounded))
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                    Text("/ \(MountainCatalog.all.count) 座")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.inkSecondary)
                }
            }

            VStack(alignment: .leading, spacing: 9) {
                Label(store.rank.title, systemImage: store.rank.symbol)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(Palette.moss)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Palette.moss.opacity(0.12), in: Capsule())
                    .symbolEffect(.bounce, value: store.summitedCount)

                Text(allDone ? "十座全數完登！" : "你的完登手札")
                    .font(.system(size: 25, weight: .bold, design: .serif))
                    .foregroundStyle(Palette.ink)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .cardStyle(padding: 18)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(store.summitedCount) 座", label: "已完登", symbol: "checkmark.seal.fill")
            StatTile(value: store.totalElevation.elevationLabel, label: "累積海拔", symbol: "mountain.2.fill")
            StatTile(value: "\(Int((store.progress * 100).rounded()))%", label: "完登進度", symbol: "chart.bar.fill")
        }
    }

    // MARK: - Next recommendation

    private func nextCard(_ mountain: Mountain) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            SectionHeader(title: "下一座推薦", symbol: "arrow.forward.circle.fill")

            NavigationLink(value: mountain) {
                HStack(spacing: 14) {
                    Image(mountain.coverAsset)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 104, height: 104)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                    VStack(alignment: .leading, spacing: 5) {
                        Text(mountain.badge)
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(Palette.orange)
                        Text(mountain.name)
                            .font(.system(size: 22, weight: .bold, design: .serif))
                            .foregroundStyle(Palette.ink)
                        Text("\(mountain.elevationText) m · \(mountain.daysText) · \(mountain.difficultyText)")
                            .font(.caption)
                            .foregroundStyle(Palette.inkSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.right.circle.fill")
                            Text("查看路線")
                        }
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.moss)
                        .padding(.top, 2)
                    }
                    Spacer(minLength: 0)
                }
                .padding(10)
                .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Palette.line.opacity(0.85), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
        }
        .cardStyle(padding: 18)
    }

    // MARK: - Stamp grid

    private var stampSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "完登徽章", symbol: "rosette")

            LazyVGrid(columns: stampColumns, spacing: 18) {
                ForEach(MountainCatalog.all) { mountain in
                    let summited = store.isSummited(mountain)
                    NavigationLink(value: mountain) {
                        StampView(mountain: mountain, summited: summited)
                    }
                    .buttonStyle(.plain)
                    .scrollTransition(.animated) { content, phase in
                        content
                            .scaleEffect(phase.isIdentity ? 1 : 0.92)
                            .opacity(phase.isIdentity ? 1 : 0.66)
                    }
                }
            }
        }
        .cardStyle(padding: 18)
    }
}

private struct StampView: View {
    let mountain: Mountain
    let summited: Bool

    var body: some View {
        VStack(spacing: 7) {
            ZStack {
                Image(mountain.coverAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 82, height: 82)
                    .clipped()
                    .clipShape(Circle())
                    .saturation(summited ? 1 : 0)
                    .opacity(summited ? 1 : 0.42)

                if summited {
                    Circle()
                        .strokeBorder(
                            AngularGradient(colors: [Palette.gold, Palette.orange, Palette.gold], center: .center),
                            lineWidth: 3
                        )
                        .frame(width: 92, height: 92)
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Palette.gold)
                        .background(Circle().fill(Palette.surface).frame(width: 23, height: 23))
                        .offset(x: 31, y: 31)
                        .transition(.scale.combined(with: .opacity))
                } else {
                    Circle()
                        .strokeBorder(Palette.line, lineWidth: 2)
                        .frame(width: 92, height: 92)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Palette.inkTertiary)
                        .frame(width: 24, height: 24)
                        .background(Palette.surfaceRaised, in: Circle())
                        .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                        .offset(x: 31, y: 31)
                }
            }
            .frame(width: 100, height: 100)
            .animation(.spring(response: 0.45, dampingFraction: 0.75), value: summited)

            Text(mountain.name)
                .font(.caption.weight(.bold))
                .foregroundStyle(summited ? Palette.ink : Palette.inkSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(summited ? mountain.elevationText + " m" : "尚未完登")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .foregroundStyle(summited ? Palette.moss : Palette.inkTertiary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(summited ? "\(mountain.name)，已完登" : "\(mountain.name)，尚未完登")
    }
}
