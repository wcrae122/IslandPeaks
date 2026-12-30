import Foundation

enum SummitRank: Int, CaseIterable, Comparable {
    case novice = 0
    case explorer = 1
    case trekker = 2
    case collector = 3
    case legend = 4

    static func < (lhs: SummitRank, rhs: SummitRank) -> Bool {
        lhs.rawValue < rhs.rawValue
    }

    /// 達到這個完登座數就會升到該等級。
    var threshold: Int {
        switch self {
        case .novice: 0
        case .explorer: 2
        case .trekker: 4
        case .collector: 7
        case .legend: 10
        }
    }

    var title: String {
        switch self {
        case .novice: "見習山友"
        case .explorer: "山林旅人"
        case .trekker: "稜線行者"
        case .collector: "島峰收藏家"
        case .legend: "完登傳說"
        }
    }

    var symbol: String {
        switch self {
        case .novice: "leaf.fill"
        case .explorer: "figure.hiking"
        case .trekker: "mountain.2.fill"
        case .collector: "binoculars.fill"
        case .legend: "trophy.fill"
        }
    }
}

enum HikePlanner {
    /// 完登進度，回傳 0...1；沒有收錄任何山岳時回傳 0。
    static func progress(summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> Double {
        guard !mountains.isEmpty else { return 0 }
        let known = Set(mountains.map(\.id))
        let count = summited.intersection(known).count
        return min(max(Double(count) / Double(mountains.count), 0), 1)
    }

    /// 只累加真實存在於圖鑑中的山岳，避免壞資料讓數字膨脹。
    static func totalElevation(summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> Int {
        mountains.filter { summited.contains($0.id) }.reduce(0) { $0 + $1.elevation }
    }

    static func rank(for count: Int) -> SummitRank {
        SummitRank.allCases.last { count >= $0.threshold } ?? .novice
    }

    static func rank(summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> SummitRank {
        let known = Set(mountains.map(\.id))
        return rank(for: summited.intersection(known).count)
    }

    /// 還沒完登的山，依「難度低 → 里程短 → 海拔高」排序，適合當下一座推薦。
    static func remaining(from summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> [Mountain] {
        mountains
            .filter { !summited.contains($0.id) }
            .sorted { lhs, rhs in
                if lhs.difficulty != rhs.difficulty { return lhs.difficulty < rhs.difficulty }
                if lhs.distanceKm != rhs.distanceKm { return lhs.distanceKm < rhs.distanceKm }
                return lhs.elevation > rhs.elevation
            }
    }

    static func recommendedNext(from summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> Mountain? {
        remaining(from: summited, mountains: mountains).first
    }

    /// 列表頁與照片牆共用的搜尋：比對山名、英文名、山脈、地點、稱號與標語。
    static func filter(query: String, range: MountainRange?, mountains: [Mountain] = MountainCatalog.all) -> [Mountain] {
        let keyword = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return mountains.filter { mountain in
            if let range, mountain.range != range { return false }
            guard !keyword.isEmpty else { return true }
            let haystack = [
                mountain.name, mountain.englishName, mountain.range.name, mountain.range.englishName,
                mountain.location, mountain.badge, mountain.tagline
            ].joined(separator: " ").lowercased()
            return haystack.contains(keyword)
        }
    }

    static func isAllCompleted(_ summited: Set<String>, mountains: [Mountain] = MountainCatalog.all) -> Bool {
        !mountains.isEmpty && mountains.allSatisfy { summited.contains($0.id) }
    }
}
