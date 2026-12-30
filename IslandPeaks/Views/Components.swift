import SwiftUI

// MARK: - Section header

struct SectionHeader: View {
    let title: String
    let symbol: String

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Text(title)
                .font(.system(size: 25, weight: .bold, design: .serif))
                .foregroundStyle(Palette.ink)
            Spacer(minLength: 8)
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Palette.moss)
                .frame(width: 40, height: 40)
                .background(Palette.moss.opacity(0.12), in: Circle())
        }
    }
}

// MARK: - Range filter chips

struct RangeChip: View {
    let title: String
    let symbol: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .font(.caption.weight(.semibold))
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .foregroundStyle(isSelected ? Color.adaptive(light: "FFFFFF", dark: "06231B") : Palette.inkSecondary)
            .background(
                Capsule(style: .continuous)
                    .fill(isSelected ? Palette.moss : Palette.surface)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(isSelected ? Color.clear : Palette.line, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct RangeChipBar: View {
    @Binding var selection: MountainRange?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 8) {
                RangeChip(title: "全部", symbol: "square.grid.2x2.fill", isSelected: selection == nil) {
                    guard selection != nil else { return }
                    SoundPlayer.shared.play(.tap)
                    withAnimation(.snappy(duration: 0.3)) { selection = nil }
                }
                ForEach(MountainRange.allCases) { range in
                    RangeChip(title: range.name, symbol: range.symbol, isSelected: selection == range) {
                        SoundPlayer.shared.play(.tap)
                        withAnimation(.snappy(duration: 0.3)) {
                            selection = (selection == range) ? nil : range
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Mountain list row

struct MountainRow: View {
    let mountain: Mountain
    let isSummited: Bool

    var body: some View {
        HStack(spacing: 14) {
            Image(mountain.coverAsset)
                .resizable()
                .scaledToFill()
                .frame(width: 92, height: 96)
                .clipped()
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Text(mountain.range.name)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 4)
                        .background(.black.opacity(0.42), in: Capsule())
                        .padding(7)
                }

            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(mountain.name)
                        .font(.system(size: 19, weight: .bold, design: .serif))
                        .foregroundStyle(Palette.ink)
                    if isSummited {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundStyle(Palette.gold)
                            .symbolEffect(.bounce, value: isSummited)
                    }
                }
                Text("\(mountain.englishName) · \(mountain.badge)")
                    .font(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                    .lineLimit(1)
                HStack(spacing: 8) {
                    Label(mountain.elevationText + " m", systemImage: "mountain.2.fill")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(Palette.moss)
                    Text("·")
                        .foregroundStyle(Palette.inkTertiary)
                    Text("\(mountain.daysText) \(mountain.distanceText)")
                        .font(.caption)
                        .foregroundStyle(Palette.inkSecondary)
                }
                HStack(spacing: 4) {
                    Text(mountain.difficultyStars)
                        .font(.caption2)
                        .foregroundStyle(Palette.gold)
                    Text(mountain.difficultyText)
                        .font(.caption2)
                        .foregroundStyle(Palette.inkSecondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(Palette.line, lineWidth: 1)
        )
    }
}

// MARK: - Small stat tile

struct StatTile: View {
    let value: String
    let label: String
    let symbol: String

    var body: some View {
        VStack(spacing: 5) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.moss)
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.65)
            Text(label)
                .font(.caption2)
                .foregroundStyle(Palette.inkSecondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .padding(.horizontal, 6)
        .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Palette.line.opacity(0.8), lineWidth: 1)
        )
    }
}

// MARK: - Progress ring

struct ProgressRing: View {
    let progress: Double
    var size: CGFloat = 72
    var lineWidth: CGFloat = 8

    var body: some View {
        ZStack {
            Circle()
                .stroke(Palette.line, lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    AngularGradient(colors: [Palette.moss, Palette.gold, Palette.moss], center: .center),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
        }
        .frame(width: size, height: size)
        .animation(.spring(response: 0.8, dampingFraction: 0.82), value: progress)
    }
}

// MARK: - Photo wall tile

struct PhotoTile: View {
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
                    colors: [.clear, .black.opacity(0.08), .black.opacity(0.78)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 3) {
                    Text(mountain.range.name)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Palette.gold)
                    Text(mountain.name)
                        .font(.system(size: 20, weight: .bold, design: .serif))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                    Text(mountain.elevationText + " m")
                        .font(.system(size: 12, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.86))
                }
                .padding(12)
            }
            .overlay(alignment: .topTrailing) {
                Image(systemName: isSummited ? "checkmark.seal.fill" : "arrow.up.right")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isSummited ? Palette.gold : .white)
                    .frame(width: 30, height: 30)
                    .background(.black.opacity(0.32), in: Circle())
                    .padding(10)
            }
        }
        .aspectRatio(3.0 / 4.0, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Palette.line.opacity(0.6), lineWidth: 1)
        )
    }
}

// MARK: - AsyncImage community card

struct CommunityCard: View {
    let post: CommunityPost

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AsyncImage(url: post.remoteURL, transaction: Transaction(animation: .easeInOut(duration: 0.35))) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Image(post.fallbackAsset).resizable().scaledToFill()
                default:
                    ZStack {
                        Image(post.fallbackAsset).resizable().scaledToFill().blur(radius: 6)
                        ProgressView().tint(.white)
                    }
                }
            }
            .frame(width: 226, height: 148)
            .clipped()
            .overlay(alignment: .bottomLeading) {
                LinearGradient(colors: [.clear, .black.opacity(0.65)], startPoint: .center, endPoint: .bottom)
                    .frame(height: 70)
                    .frame(maxHeight: .infinity, alignment: .bottom)
                    .allowsHitTesting(false)
            }
            .overlay(alignment: .bottomLeading) {
                Text(post.title)
                    .font(.system(size: 16, weight: .bold, design: .serif))
                    .foregroundStyle(.white)
                    .padding(12)
            }

            HStack(spacing: 6) {
                Image(systemName: "camera.aperture")
                    .font(.caption)
                    .foregroundStyle(Palette.moss)
                Text("攝影：\(post.author)")
                    .font(.caption)
                    .foregroundStyle(Palette.inkSecondary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
        }
        .frame(width: 226)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Palette.line, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
}

// MARK: - Summit celebration particles

/// 用 `.id(trigger)` 重新建立，每次按下「標記完登」都會從按鈕中心炸開一圈金色粒子。
struct SummitBurst: View {
    @State private var expanded = false

    private let colors: [Color] = [Palette.gold, Palette.orange, Palette.moss, .white]

    var body: some View {
        ZStack {
            ForEach(0..<16, id: \.self) { index in
                let angle = Double(index) / 16.0 * Double.pi * 2
                let distance = CGFloat(64 + (index % 4) * 16)
                Image(systemName: index % 3 == 0 ? "sparkle" : (index % 3 == 1 ? "leaf.fill" : "circle.fill"))
                    .font(.system(size: index % 3 == 0 ? 17 : (index % 3 == 1 ? 12 : 6)))
                    .foregroundStyle(colors[index % colors.count])
                    .offset(
                        x: expanded ? CGFloat(cos(angle)) * distance : 0,
                        y: expanded ? CGFloat(sin(angle)) * distance : 0
                    )
                    .scaleEffect(expanded ? 0.25 : 1)
                    .opacity(expanded ? 0 : 1)
                    .animation(.easeOut(duration: 0.95).delay(Double(index) * 0.012), value: expanded)
            }
        }
        .allowsHitTesting(false)
        .onAppear { expanded = true }
    }
}
