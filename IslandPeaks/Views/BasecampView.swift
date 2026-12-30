import AVFoundation
import AVKit
import SwiftUI

struct WebDestination: Hashable {
    let title: String
    let urlString: String
}

struct BasecampView: View {
    @Environment(MountainStore.self) private var store

    @State private var path: NavigationPath
    @State private var topicIndex: Int

    init() {
        _topicIndex = State(initialValue: DemoLaunch.guideTopicIndex)

        var initialPath = NavigationPath()
        if DemoLaunch.has("-demoWeb") {
            // 官方申請網站有時會顯示「系統維護中」，展示時改用同一個 WebView 載入玉山的維基百科頁。
            let destination = WebDestination(title: "維基百科・玉山", urlString: MountainCatalog.yushan.wikiURL.absoluteString)
            initialPath.append(destination)
        }
        _path = State(initialValue: initialPath)
    }

    private let items = GuideCatalog.packingItems

    private var packedCount: Int {
        store.packedCount(in: items)
    }

    private var isAllPacked: Bool {
        packedCount == items.count
    }

    private var packProgress: Double {
        Double(packedCount) / Double(max(items.count, 1))
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 24) {
                        intro
                        topicsSection.id("topics")
                        filmSection.id("film")
                        packingSection.id("packing")
                        webSection.id("web")
                        sourceNote
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 6)
                    .padding(.bottom, 36)
                    .frame(maxWidth: 760)
                    .frame(maxWidth: .infinity)
                }
                .scrollIndicators(.hidden)
                .background(Palette.background.ignoresSafeArea())
                .onAppear {
                    guard let anchor = DemoLaunch.scrollAnchor, ["topics", "film", "packing", "web"].contains(anchor) else { return }
                    for delay in [0.8, 1.9] {
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                proxy.scrollTo(anchor, anchor: .top)
                            }
                        }
                    }
                }
            }
            .navigationTitle("行前基地")
            .navigationDestination(for: WebDestination.self) { destination in
                if let url = URL(string: destination.urlString) {
                    WebGuideView(title: destination.title, url: url)
                }
            }
        }
    }

    // MARK: - Intro

    private var intro: some View {
        Text("把功課做在山上。")
            .font(.system(size: 28, weight: .bold, design: .serif))
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Three lessons (TabView + .page)

    private var topicsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "行前三大功課", symbol: "checklist")

            TabView(selection: $topicIndex) {
                ForEach(Array(GuideCatalog.topics.enumerated()), id: \.element.id) { index, topic in
                    TopicCard(topic: topic, index: index, total: GuideCatalog.topics.count)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 320)

            HStack(spacing: 8) {
                ForEach(GuideCatalog.topics.indices, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            topicIndex = index
                        }
                    } label: {
                        Capsule(style: .continuous)
                            .fill(index == topicIndex ? Palette.moss : Palette.line)
                            .frame(width: index == topicIndex ? 26 : 8, height: 8)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("第 \(index + 1) 個功課")
                }
                Spacer()
                Text("\(topicIndex + 1) / \(GuideCatalog.topics.count)")
                    .font(.caption.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Palette.inkSecondary)
            }
            .padding(.horizontal, 4)
        }
        .onChange(of: topicIndex) { _, _ in
            SoundPlayer.shared.play(.pick)
        }
    }

    // MARK: - Film (VideoPlayer)

    private var filmSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "山岳影院", symbol: "film.fill")
            MountainFilmView()
        }
    }

    // MARK: - Packing checklist

    private var packingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "打包清單", symbol: "backpack.fill")

            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    ZStack {
                        ProgressRing(progress: packProgress, size: 58, lineWidth: 6)
                        Text("\(packedCount)/\(items.count)")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundStyle(Palette.ink)
                            .contentTransition(.numericText())
                    }
                    Text(isAllPacked ? "背包準備好了！" : "還差 \(items.count - packedCount) 項")
                        .font(.headline)
                        .foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                    Spacer(minLength: 4)
                    Button {
                        let wasAllPacked = isAllPacked
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.82)) {
                            store.setAllPacked(items, packed: !wasAllPacked)
                        }
                        SoundPlayer.shared.play(wasAllPacked ? .tap : .success)
                    } label: {
                        Label(isAllPacked ? "全部取消" : "一鍵打包", systemImage: isAllPacked ? "arrow.counterclockwise" : "sparkles")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(isAllPacked ? Palette.inkSecondary : Palette.moss)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 8)
                            .background((isAllPacked ? Palette.line.opacity(0.6) : Palette.moss.opacity(0.14)), in: Capsule())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 12)

                Divider()
                    .overlay(Palette.line)
                    .padding(.bottom, 2)

                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    packingRow(item, isLast: index == items.count - 1)
                }
            }
            .cardStyle(padding: 16)
            .sensoryFeedback(.success, trigger: isAllPacked) { _, newValue in newValue }
        }
    }

    private func packingRow(_ item: PackingItem, isLast: Bool) -> some View {
        let packed = store.isPacked(item)
        return VStack(spacing: 0) {
            Button {
                withAnimation(.snappy(duration: 0.25)) {
                    _ = store.togglePacked(item)
                }
                SoundPlayer.shared.play(.tap)
            } label: {
                HStack(spacing: 11) {
                    Image(systemName: packed ? "checkmark.circle.fill" : "circle")
                        .font(.title3)
                        .foregroundStyle(packed ? Palette.moss : Palette.inkTertiary)
                        .contentTransition(.symbolEffect(.replace))
                        .symbolEffect(.bounce, value: packed)
                    Image(systemName: item.symbol)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.moss)
                        .frame(width: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 6) {
                            Text(item.name)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(packed ? Palette.inkSecondary : Palette.ink)
                                .strikethrough(packed, color: Palette.inkTertiary)
                            if item.isEssential {
                                Text("必備")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Palette.orange)
                                    .padding(.horizontal, 5)
                                    .padding(.vertical, 2)
                                    .background(Palette.orange.opacity(0.12), in: Capsule())
                            }
                        }
                        Text(item.note)
                            .font(.caption)
                            .foregroundStyle(Palette.inkSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if !isLast {
                Divider()
                    .overlay(Palette.line.opacity(0.7))
            }
        }
    }

    // MARK: - Web resources

    private var webSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "延伸站點", symbol: "safari.fill")

            VStack(spacing: 10) {
                ForEach(GuideCatalog.webResources) { resource in
                    if let url = resource.url {
                        NavigationLink {
                            WebGuideView(title: resource.title, url: url)
                        } label: {
                            WebResourceRow(resource: resource)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var sourceNote: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "info.circle.fill")
                .font(.caption)
                .foregroundStyle(Palette.moss)
                .padding(.top, 1)
            Text("素材來源：照片 Wikimedia Commons（CC BY / CC BY-SA / CC0）；音效 Kenney Interface Sounds（CC0）；圖示 Material Design Icons（Apache 2.0）。完整清單見 GitHub 的 CREDITS.md。")
                .font(.caption2)
                .foregroundStyle(Palette.inkTertiary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Topic card

private struct TopicCard: View {
    let topic: GuideTopic
    let index: Int
    let total: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack {
                Image(systemName: topic.symbol)
                    .font(.title2.weight(.semibold))
                    .symbolEffect(.pulse, options: .repeating)
                Spacer()
                Text(String(format: "%02d / %02d", index + 1, total))
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .opacity(0.75)
            }

            Text(topic.title)
                .font(.system(size: 28, weight: .bold, design: .serif))

            Spacer(minLength: 4)

            VStack(alignment: .leading, spacing: 9) {
                ForEach(topic.steps) { step in
                    HStack(alignment: .top, spacing: 9) {
                        Circle()
                            .fill(.white.opacity(0.72))
                            .frame(width: 5, height: 5)
                            .padding(.top, 7)
                        Text(step.text)
                            .font(.footnote.weight(.medium))
                            .lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(22)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .foregroundStyle(.white)
        .background(
            LinearGradient(
                colors: [Color(hex: topic.accentHex), Color(hex: topic.accentHex).opacity(0.72)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: Color(hex: topic.accentHex).opacity(0.24), radius: 16, x: 0, y: 8)
        .padding(.horizontal, 2)
        .padding(.vertical, 4)
    }
}

// MARK: - Film player

final class FilmPlayer {
    let player = AVQueuePlayer()
    private var looper: AVPlayerLooper?

    init(url: URL) {
        player.isMuted = true
        let item = AVPlayerItem(url: url)
        looper = AVPlayerLooper(player: player, templateItem: item)
    }
}

struct MountainFilmView: View {
    @State private var film: FilmPlayer?

    init() {
        if let url = Bundle.main.url(forResource: "mountain_film", withExtension: "mp4") {
            let player = FilmPlayer(url: url)
            _film = State(initialValue: player)
        } else {
            _film = State(initialValue: nil)
        }
    }

    var body: some View {
        Group {
            if let film {
                VideoPlayer(player: film.player)
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    .overlay(alignment: .topLeading) {
                        Label("島峰誌 · 山岳影院", systemImage: "play.rectangle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(.black.opacity(0.36), in: Capsule())
                            .padding(12)
                            .allowsHitTesting(false)
                    }
                    .overlay(alignment: .bottomTrailing) {
                        Text("00:08 · 無聲放映")
                            .font(.caption2.weight(.semibold))
                            .foregroundStyle(.white.opacity(0.92))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(.black.opacity(0.36), in: Capsule())
                            .padding(12)
                            .allowsHitTesting(false)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(Palette.line.opacity(0.7), lineWidth: 1)
                            .allowsHitTesting(false)
                    )
                    .shadow(color: Color.black.opacity(0.16), radius: 16, x: 0, y: 8)
                    .onAppear {
                        if DemoLaunch.autoPlayFilm {
                            film.player.seek(to: CMTime(seconds: 2.2, preferredTimescale: 600))
                            film.player.play()
                        }
                    }
            } else {
                ZStack {
                    Palette.surfaceRaised
                    VStack(spacing: 8) {
                        Image(systemName: "film")
                            .font(.largeTitle)
                            .foregroundStyle(Palette.inkTertiary)
                        Text("找不到影片素材")
                            .font(.subheadline)
                            .foregroundStyle(Palette.inkSecondary)
                    }
                }
                .aspectRatio(16.0 / 9.0, contentMode: .fit)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            }
        }
    }
}

// MARK: - Web resource row

private struct WebResourceRow: View {
    let resource: WebResource

    var body: some View {
        HStack(spacing: 13) {
            Image(systemName: resource.symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Palette.moss)
                .frame(width: 42, height: 42)
                .background(Palette.moss.opacity(0.12), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(resource.title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text(resource.subtitle)
                    .font(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 6)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(Palette.inkTertiary)
        }
        .padding(13)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Palette.line, lineWidth: 1)
        )
    }
}
