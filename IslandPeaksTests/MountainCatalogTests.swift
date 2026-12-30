import XCTest
@testable import IslandPeaks

final class MountainCatalogTests: XCTestCase {
    func testCatalogHasTenMountainsWithUniqueIDsAndNames() {
        let all = MountainCatalog.all
        XCTAssertEqual(all.count, 10)
        XCTAssertEqual(Set(all.map(\.id)).count, 10)
        XCTAssertEqual(Set(all.map(\.name)).count, 10)
        XCTAssertEqual(MountainCatalog.mountain(id: "yushan")?.name, "玉山主峰")
        XCTAssertNil(MountainCatalog.mountain(id: "unknown"))
    }

    func testAllFiveRangesArePresentAndUsed() {
        XCTAssertEqual(MountainCatalog.ranges, [.central, .snow, .yushan, .alishan, .coastal])
        XCTAssertEqual(MountainCatalog.mountains(in: .central).count, 5)
        XCTAssertEqual(MountainCatalog.mountains(in: .snow).count, 2)
        XCTAssertEqual(MountainCatalog.mountains(in: .yushan).count, 1)
        XCTAssertEqual(MountainCatalog.mountains(in: .alishan).count, 1)
        XCTAssertEqual(MountainCatalog.mountains(in: .coastal).count, 1)
        for range in MountainRange.allCases {
            XCTAssertFalse(MountainCatalog.mountains(in: range).isEmpty, "\(range.name) 應該至少有一座山")
            XCTAssertFalse(range.name.isEmpty)
            XCTAssertFalse(range.englishName.isEmpty)
            XCTAssertFalse(range.summary.isEmpty)
            XCTAssertFalse(range.symbol.isEmpty)
        }
    }

    func testCatalogIsSortedByElevationDescending() {
        let elevations = MountainCatalog.all.map(\.elevation)
        XCTAssertEqual(elevations, elevations.sorted(by: >))
        XCTAssertEqual(MountainCatalog.all.first?.id, "yushan")
        XCTAssertEqual(MountainCatalog.all.last?.id, "xingang")
    }

    func testKnownElevationsAndBadges() {
        XCTAssertEqual(MountainCatalog.yushan.elevation, 3952)
        XCTAssertEqual(MountainCatalog.xueshan.elevation, 3886)
        XCTAssertEqual(MountainCatalog.nanhu.elevation, 3742)
        XCTAssertEqual(MountainCatalog.qilai.elevation, 3560)
        XCTAssertEqual(MountainCatalog.dabajian.elevation, 3492)
        XCTAssertEqual(MountainCatalog.hehuan.elevation, 3417)
        XCTAssertEqual(MountainCatalog.shimen.elevation, 3237)
        XCTAssertEqual(MountainCatalog.beidawu.elevation, 3092)
        XCTAssertEqual(MountainCatalog.data.elevation, 2663)
        XCTAssertEqual(MountainCatalog.xingang.elevation, 1682)
        XCTAssertEqual(MountainCatalog.yushan.range, .yushan)
        XCTAssertEqual(MountainCatalog.data.range, .alishan)
        XCTAssertEqual(MountainCatalog.xingang.range, .coastal)
        XCTAssertEqual(MountainCatalog.data.name, "大塔山")
        XCTAssertEqual(MountainCatalog.xingang.badge, "海岸山脈最高峰")
    }

    func testEveryMountainHasCompleteEditorialContent() {
        for mountain in MountainCatalog.all {
            XCTAssertFalse(mountain.name.isEmpty)
            XCTAssertFalse(mountain.englishName.isEmpty)
            XCTAssertFalse(mountain.location.isEmpty)
            XCTAssertFalse(mountain.badge.isEmpty)
            XCTAssertFalse(mountain.tagline.isEmpty)
            XCTAssertGreaterThanOrEqual(mountain.summary.count, 30, "\(mountain.name) 的摘要太短")
            XCTAssertGreaterThanOrEqual(mountain.story.count, 2, "\(mountain.name) 的故事應有兩段")
            XCTAssertTrue(mountain.story.allSatisfy { $0.count >= 30 })
            XCTAssertGreaterThanOrEqual(mountain.highlights.count, 4, "\(mountain.name) 應有四個亮點")
            XCTAssertGreaterThanOrEqual(mountain.route.count, 2, "\(mountain.name) 的路線應有節點")
            XCTAssertGreaterThanOrEqual(mountain.days, 1)
            XCTAssertGreaterThan(mountain.distanceKm, 0)
            XCTAssertTrue((1...5).contains(mountain.difficulty))
            XCTAssertFalse(mountain.bestSeason.isEmpty)
            XCTAssertFalse(mountain.water.isEmpty)
            XCTAssertFalse(mountain.permit.isEmpty)
        }
    }

    func testEveryMountainHasThreePhotosWithCredits() {
        var assetNames: [String] = []
        for mountain in MountainCatalog.all {
            XCTAssertEqual(mountain.gallery.count, 3, "\(mountain.name) 應有三張照片")
            XCTAssertEqual(mountain.coverAsset, "\(mountain.id)-1")
            for photo in mountain.gallery {
                XCTAssertFalse(photo.caption.isEmpty)
                XCTAssertFalse(photo.credit.isEmpty)
                XCTAssertFalse(photo.license.isEmpty)
                XCTAssertTrue(photo.id.hasPrefix("\(mountain.id)-"))
                assetNames.append(photo.id)
            }
        }
        XCTAssertEqual(assetNames.count, 30)
        XCTAssertEqual(Set(assetNames).count, 30, "照片 asset 名稱不可重複")
    }

    func testRouteStopsAreValidAndReachTheSummit() {
        for mountain in MountainCatalog.all {
            let route = mountain.route
            XCTAssertEqual(Set(route.map(\.id)).count, route.count, "\(mountain.name) 路線節點不可重複")
            for stop in route {
                XCTAssertGreaterThan(stop.elevation, 0)
                XCTAssertLessThanOrEqual(stop.elevation, mountain.elevation, "\(mountain.name) 的 \(stop.name) 不應高於山頂")
                XCTAssertTrue((1...mountain.days).contains(stop.day))
                XCTAssertFalse(stop.note.isEmpty)
            }
            XCTAssertEqual(route.first?.day, 1, "\(mountain.name) 應從第一天開始")
            XCTAssertEqual(route.map(\.day), route.map(\.day).sorted(), "\(mountain.name) 的行程天數應由小到大")
            XCTAssertTrue(route.contains { $0.elevation == mountain.elevation }, "\(mountain.name) 的路線應包含山頂")
            XCTAssertLessThanOrEqual(route.first?.elevation ?? 0, mountain.elevation, "\(mountain.name) 應由低處起登")
        }
    }

    func testHighlightsAndWikiLinksAreValid() {
        for mountain in MountainCatalog.all {
            let highlightIDs = mountain.highlights.map(\.id)
            XCTAssertEqual(Set(highlightIDs).count, highlightIDs.count)
            XCTAssertEqual(mountain.wikiURL.scheme, "https")
            XCTAssertEqual(mountain.wikiURL.host, "zh.wikipedia.org")
            XCTAssertTrue(mountain.wikiURL.absoluteString.contains("/wiki/"))
            XCTAssertGreaterThan(mountain.wikiURL.path.count, "/wiki/".count)
            XCTAssertTrue(mountain.accentHex.count == 6)
            XCTAssertNotNil(UInt32(mountain.accentHex, radix: 16), "\(mountain.name) 的 accentHex 應為十六進位色碼")
        }
        XCTAssertTrue(MountainCatalog.xueshan.wikiURL.absoluteString.contains("%E9%9B%AA%E5%B1%B1"))
        XCTAssertTrue(MountainCatalog.xingang.wikiURL.absoluteString.contains("%E6%96%B0%E6%B8%AF%E5%A4%A7%E5%B1%B1"))
    }

    func testFeaturedListUsesConfiguredOrder() {
        XCTAssertEqual(MountainCatalog.featuredIDs, ["yushan", "xueshan", "nanhu", "beidawu"])
        XCTAssertEqual(MountainCatalog.featured.map(\.id), MountainCatalog.featuredIDs)
        XCTAssertEqual(MountainCatalog.featured.count, 4)
    }

    func testFormattingHelpers() {
        XCTAssertEqual(MountainCatalog.yushan.elevationText, "3,952")
        XCTAssertEqual(MountainCatalog.xingang.elevationText, "1,682")
        XCTAssertEqual(MountainCatalog.hehuan.elevationText, "3,417")
        XCTAssertEqual(MountainCatalog.yushan.daysText, "2 天")
        XCTAssertEqual(MountainCatalog.shimen.daysText, "1 天")
        XCTAssertEqual(MountainCatalog.shimen.distanceText, "約 1.6 km")
        XCTAssertEqual(MountainCatalog.shimen.difficultyStars, "★☆☆☆☆")
        XCTAssertEqual(MountainCatalog.nanhu.difficultyStars, "★★★★★")
        XCTAssertEqual(MountainCatalog.yushan.difficultyStars, "★★★☆☆")
        XCTAssertEqual(MountainCatalog.xueshan.difficultyText, "進階級")
        XCTAssertEqual(MountainCatalog.dabajian.difficultyText, "挑戰級")
        XCTAssertEqual(MountainCatalog.shimen.difficultyText, "親子級")
        XCTAssertTrue(MountainCatalog.yushan.shareText.contains("玉山主峰"))
        XCTAssertTrue(MountainCatalog.yushan.shareText.contains("3,952 m"))
        XCTAssertTrue(MountainCatalog.yushan.shareText.contains("島峰誌"))
    }

    func testEveryMountainIsHashableAndIdentifiable() {
        var seen = Set<Mountain>()
        for mountain in MountainCatalog.all {
            seen.insert(mountain)
            XCTAssertEqual(mountain.id, mountain.id)
        }
        XCTAssertEqual(seen.count, 10)
        XCTAssertEqual(Set(MountainCatalog.all.map(\.id)).count, 10)
    }
}
