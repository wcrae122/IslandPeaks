import Foundation

enum AppTab: String, CaseIterable, Hashable {
    case explore, peaks, gallery, basecamp, journal

    var title: String {
        switch self {
        case .explore: "探索"
        case .peaks: "山岳"
        case .gallery: "寫真"
        case .basecamp: "行前"
        case .journal: "完登"
        }
    }

    var symbol: String {
        switch self {
        case .explore: "sun.horizon.fill"
        case .peaks: "mountain.2.fill"
        case .gallery: "photo.on.rectangle.angled"
        case .basecamp: "backpack.fill"
        case .journal: "checkmark.seal.fill"
        }
    }
}

/// 讓 `simctl launch … -demoTab peaks -demoMountain yushan …` 可以直接打開指定狀態，
/// 截圖腳本就不用模擬點擊。平常從 Xcode 或桌面啟動時不會帶這些參數，行為完全不受影響。
enum DemoLaunch {
    static var arguments: [String] { ProcessInfo.processInfo.arguments }

    static func value(_ flag: String) -> String? {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        let next = arguments[index + 1]
        return next.hasPrefix("-") ? nil : next
    }

    static func has(_ flag: String) -> Bool {
        arguments.contains(flag)
    }

    static var tab: AppTab {
        guard let raw = value("-demoTab"), let tab = AppTab(rawValue: raw) else { return .explore }
        return tab
    }

    static var detailMountain: Mountain? {
        guard let id = value("-demoMountain") else { return nil }
        return MountainCatalog.mountain(id: id)
    }

    static var photoIndex: Int? {
        value("-demoPhoto").flatMap(Int.init)
    }

    static var photoLook: PhotoLook {
        value("-demoLook").flatMap(PhotoLook.init(rawValue:)) ?? .natural
    }

    static var scrollAnchor: String? {
        value("-demoScroll")
    }

    static var searchText: String {
        value("-demoSearch") ?? ""
    }

    static var rangeFilter: MountainRange? {
        value("-demoRange").flatMap(MountainRange.init(rawValue:))
    }

    static var guideTopicIndex: Int {
        guard let raw = value("-demoTopic"), let index = Int(raw) else { return 0 }
        return min(max(index, 0), GuideCatalog.topics.count - 1)
    }

    static var autoPlayFilm: Bool {
        has("-demoPlayFilm")
    }

    /// `-demoSeedSummits yushan,xueshan` 或 `-demoSeedSummits all`
    static var seedSummits: Set<String>? {
        guard let raw = value("-demoSeedSummits") else { return nil }
        if raw == "all" {
            return Set(MountainCatalog.all.map(\.id))
        }
        let valid = Set(MountainCatalog.all.map(\.id))
        let ids = raw.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        return Set(ids).intersection(valid)
    }
}
