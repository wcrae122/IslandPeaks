import XCTest
@testable import IslandPeaks

final class HikePlannerTests: XCTestCase {
    private let allIDs = Set(MountainCatalog.all.map(\.id))

    func testProgressFromEmptyToComplete() {
        XCTAssertEqual(HikePlanner.progress(summited: []), 0, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: ["yushan", "xueshan", "nanhu"]), 0.3, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: ["yushan", "xueshan", "nanhu", "qilai", "dabajian"]), 0.5, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: allIDs), 1, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: ["not-a-mountain", "yushan"]), 0.1, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: allIDs.union(["ghost"])), 1, accuracy: 0.0001)
        XCTAssertEqual(HikePlanner.progress(summited: ["yushan"], mountains: []), 0, accuracy: 0.0001)
    }

    func testTotalElevationOnlyCountsKnownMountains() {
        XCTAssertEqual(HikePlanner.totalElevation(summited: []), 0)
        XCTAssertEqual(HikePlanner.totalElevation(summited: ["yushan"]), 3952)
        XCTAssertEqual(HikePlanner.totalElevation(summited: ["yushan", "xueshan"]), 7838)
        XCTAssertEqual(HikePlanner.totalElevation(summited: ["yushan", "ghost"]), 3952)
        XCTAssertEqual(HikePlanner.totalElevation(summited: ["yushan", "xueshan", "nanhu", "qilai", "dabajian", "hehuan", "shimen", "beidawu", "data", "xingang"]), 32723)
        XCTAssertEqual(HikePlanner.totalElevation(summited: allIDs), 32723)
    }

    func testRankThresholdsAndTitles() {
        XCTAssertEqual(HikePlanner.rank(for: 0), .novice)
        XCTAssertEqual(HikePlanner.rank(for: 1), .novice)
        XCTAssertEqual(HikePlanner.rank(for: 2), .explorer)
        XCTAssertEqual(HikePlanner.rank(for: 3), .explorer)
        XCTAssertEqual(HikePlanner.rank(for: 4), .trekker)
        XCTAssertEqual(HikePlanner.rank(for: 6), .trekker)
        XCTAssertEqual(HikePlanner.rank(for: 7), .collector)
        XCTAssertEqual(HikePlanner.rank(for: 9), .collector)
        XCTAssertEqual(HikePlanner.rank(for: 10), .legend)
        XCTAssertEqual(HikePlanner.rank(for: 99), .legend)
        XCTAssertEqual(HikePlanner.rank(for: -3), .novice)
        XCTAssertEqual(SummitRank.allCases.map(\.threshold), [0, 2, 4, 7, 10])
        XCTAssertTrue(SummitRank.trekker < SummitRank.collector)
        for rank in SummitRank.allCases {
            XCTAssertFalse(rank.title.isEmpty)
            XCTAssertFalse(rank.symbol.isEmpty)
        }
    }

    func testRankFromSummitedSetIgnoresUnknownIDs() {
        XCTAssertEqual(HikePlanner.rank(summited: []), .novice)
        XCTAssertEqual(HikePlanner.rank(summited: ["ghost", "phantom"]), .novice)
        XCTAssertEqual(HikePlanner.rank(summited: ["yushan", "ghost"]), .novice)
        XCTAssertEqual(HikePlanner.rank(summited: ["yushan", "xueshan"]), .explorer)
        XCTAssertEqual(HikePlanner.rank(summited: ["yushan", "xueshan", "nanhu", "qilai"]), .trekker)
        XCTAssertEqual(HikePlanner.rank(summited: allIDs), .legend)
    }

    func testRemainingExcludesSummitedAndSortsByDifficultyThenDistance() {
        let remaining = HikePlanner.remaining(from: ["yushan", "shimen"])
        XCTAssertFalse(remaining.contains { $0.id == "yushan" || $0.id == "shimen" })
        XCTAssertEqual(remaining.count, 8)
        XCTAssertEqual(remaining.first?.id, "hehuan")
        XCTAssertEqual(remaining.last?.id, "nanhu")
        for (lhs, rhs) in zip(remaining, remaining.dropFirst()) {
            XCTAssertLessThanOrEqual(lhs.difficulty, rhs.difficulty)
            if lhs.difficulty == rhs.difficulty {
                XCTAssertLessThanOrEqual(lhs.distanceKm, rhs.distanceKm)
            }
        }
        XCTAssertTrue(HikePlanner.remaining(from: allIDs).isEmpty)
    }

    func testRecommendedNextWalksFromEasiestToHardest() {
        XCTAssertEqual(HikePlanner.recommendedNext(from: [])?.id, "shimen")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen"])?.id, "hehuan")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan"])?.id, "data")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan", "data"])?.id, "xingang")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan", "data", "xingang"])?.id, "yushan")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan", "data", "xingang", "yushan"])?.id, "xueshan")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan", "data", "xingang", "yushan", "xueshan"])?.id, "beidawu")
        XCTAssertEqual(HikePlanner.recommendedNext(from: ["shimen", "hehuan", "data", "xingang", "yushan", "xueshan", "beidawu"])?.id, "qilai")
        XCTAssertNil(HikePlanner.recommendedNext(from: allIDs))
    }

    func testFilterByQueryMatchesNameEnglishRangeAndLocation() {
        XCTAssertEqual(HikePlanner.filter(query: "", range: nil).count, 10)
        XCTAssertEqual(HikePlanner.filter(query: "   ", range: nil).count, 10)
        XCTAssertEqual(HikePlanner.filter(query: "玉山", range: nil).map(\.id), ["yushan"])
        XCTAssertEqual(HikePlanner.filter(query: " 玉山 ", range: nil).map(\.id), ["yushan"])
        XCTAssertEqual(HikePlanner.filter(query: "yushan", range: nil).map(\.id), ["yushan"])
        XCTAssertEqual(HikePlanner.filter(query: "YUSHAN", range: nil).map(\.id), ["yushan"])
        XCTAssertEqual(Set(HikePlanner.filter(query: "雪山", range: nil).map(\.id)), ["xueshan", "dabajian"])
        XCTAssertEqual(HikePlanner.filter(query: "中央山脈", range: nil).count, 5)
        XCTAssertEqual(HikePlanner.filter(query: "屏東", range: nil).map(\.id), ["beidawu"])
        XCTAssertEqual(HikePlanner.filter(query: "世紀奇峰", range: nil).map(\.id), ["dabajian"])
        XCTAssertTrue(HikePlanner.filter(query: "聖母峰", range: nil).isEmpty)
        XCTAssertTrue(HikePlanner.filter(query: "  不存在  ", range: nil).isEmpty)
    }

    func testFilterByRangeAndQueryTogether() {
        XCTAssertEqual(HikePlanner.filter(query: "", range: .central).count, 5)
        XCTAssertEqual(HikePlanner.filter(query: "", range: .snow).map(\.id), ["xueshan", "dabajian"])
        XCTAssertEqual(HikePlanner.filter(query: "", range: .yushan).map(\.id), ["yushan"])
        XCTAssertEqual(HikePlanner.filter(query: "雪山", range: .snow).count, 2)
        XCTAssertTrue(HikePlanner.filter(query: "雪山", range: .central).isEmpty)
        XCTAssertTrue(HikePlanner.filter(query: "玉山", range: .coastal).isEmpty)
        XCTAssertEqual(HikePlanner.filter(query: "阿里山", range: .alishan).map(\.id), ["data"])
    }

    func testAllCompletedFlag() {
        XCTAssertFalse(HikePlanner.isAllCompleted([]))
        XCTAssertFalse(HikePlanner.isAllCompleted(Set(allIDs.dropLast())))
        XCTAssertTrue(HikePlanner.isAllCompleted(allIDs))
        XCTAssertTrue(HikePlanner.isAllCompleted(allIDs.union(["ghost"])))
        XCTAssertFalse(HikePlanner.isAllCompleted(allIDs, mountains: []))
    }
}
