import SwiftUI
import UIKit

extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if value.hasPrefix("#") { value.removeFirst() }
        var number: UInt64 = 0
        Scanner(string: value).scanHexInt64(&number)
        let red = CGFloat((number >> 16) & 0xFF) / 255
        let green = CGFloat((number >> 8) & 0xFF) / 255
        let blue = CGFloat(number & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}

extension Color {
    init(hex: String, alpha: Double = 1) {
        self.init(uiColor: UIColor(hex: hex, alpha: CGFloat(alpha)))
    }

    /// 依淺色／深色模式自動切換的顏色，讓整個 App 不必寫死外觀。
    static func adaptive(light: String, dark: String) -> Color {
        Color(uiColor: UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

enum Palette {
    static let background = Color.adaptive(light: "F4EFE5", dark: "0A110F")
    static let surface = Color.adaptive(light: "FFFDF8", dark: "131E1A")
    static let surfaceRaised = Color.adaptive(light: "FFFFFF", dark: "1B2A24")
    static let ink = Color.adaptive(light: "17231E", dark: "F4F1E7")
    static let inkSecondary = Color.adaptive(light: "5D6C64", dark: "A9B7AF")
    static let inkTertiary = Color.adaptive(light: "89948D", dark: "72837A")
    static let line = Color.adaptive(light: "E5DDCC", dark: "263630")
    static let moss = Color.adaptive(light: "1E6B58", dark: "72D6B7")
    static let orange = Color.adaptive(light: "D56B32", dark: "FF9C63")
    static let gold = Color(hex: "E4B44C")
    static let heroInk = Color.white
    static let danger = Color.adaptive(light: "B3402F", dark: "FF8A75")
}

// MARK: - Reusable ViewModifier

/// 把所有卡片共用的圓角、背景、邊線與陰影收進同一個 ViewModifier。
struct CardBackground: ViewModifier {
    var padding: CGFloat = 16
    var radius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(Palette.line, lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 8)
    }
}

extension View {
    func cardStyle(padding: CGFloat = 16, radius: CGFloat = 24) -> some View {
        modifier(CardBackground(padding: padding, radius: radius))
    }
}

// MARK: - Photo looks (image effect modifiers)

enum PhotoLook: String, CaseIterable, Identifiable, Hashable {
    case natural
    case film
    case mist

    var id: String { rawValue }

    var name: String {
        switch self {
        case .natural: "原色"
        case .film: "底片"
        case .mist: "霧林"
        }
    }

    var symbol: String {
        switch self {
        case .natural: "camera.fill"
        case .film: "camera.filters"
        case .mist: "cloud.fog.fill"
        }
    }
}

/// 用飽和度、對比、色相旋轉、模糊與混合來做出三種照片風格。
struct PhotoLookModifier: ViewModifier {
    let look: PhotoLook

    @ViewBuilder
    func body(content: Content) -> some View {
        switch look {
        case .natural:
            content
        case .film:
            content
                .saturation(0.82)
                .contrast(1.14)
                .brightness(-0.02)
                .colorMultiply(Color(red: 1.0, green: 0.97, blue: 0.9))
                .overlay { Color(hex: "3B2A1A").opacity(0.1).blendMode(.multiply) }
        case .mist:
            content
                .saturation(0.58)
                .contrast(0.9)
                .brightness(0.05)
                .hueRotation(.degrees(-10))
                .blur(radius: 1.4)
                .overlay { Color(hex: "BFD9D2").opacity(0.22).blendMode(.screen) }
        }
    }
}

// MARK: - Shared formatting helpers

/// 海拔固定用千分位逗號顯示（3,952 m），不隨裝置語系變成 3.952 或 3952。
enum ElevationFormat {
    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = ","
        formatter.groupingSize = 3
        return formatter
    }()

    static func string(_ value: Int) -> String {
        formatter.string(from: NSNumber(value: value)) ?? String(value)
    }
}

extension Int {
    var elevationLabel: String {
        "\(ElevationFormat.string(self)) m"
    }
}
