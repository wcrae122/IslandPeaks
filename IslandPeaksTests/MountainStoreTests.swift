import XCTest
@testable import IslandPeaks

final class MountainStoreTests: XCTestCase {
    private func makeDefaults() -> (defaults: UserDefaults, suite: String) {
        let suite = "IslandPeaksTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return (defaults, suite)
    }

    func testFreshStoreIsEmpty() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = MountainStore(defaults: defaults, seedDemo: false)

        XCTAssertEqual(store.summitedIDs, [])
        XCTAssertEqual(store.summitedCount, 0)
        XCTAssertEqual(store.totalElevation, 0)
        XCTAssertEqual(store.progress, 0, accuracy: 0.0001)
        XCTAssertEqual(store.rank, .novice)
        XCTAssertFalse(store.isAllCompleted)
        XCTAssertTrue(store.summitedMountains.isEmpty)
        XCTAssertFalse(store.isSummited(MountainCatalog.yushan))
    }

    func testToggleSummitAddsAndRemoves() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = MountainStore(defaults: defaults, seedDemo: false)
        let yushan = MountainCatalog.yushan

        XCTAssertTrue(store.toggleSummit(yushan))
        XCTAssertTrue(store.isSummited(yushan))
        XCTAssertEqual(store.summitedCount, 1)
        XCTAssertEqual(store.totalElevation, 3952)
        XCTAssertEqual(store.progress, 0.1, accuracy: 0.0001)
        XCTAssertEqual(store.rank, .novice)

        XCTAssertFalse(store.toggleSummit(yushan))
        XCTAssertFalse(store.isSummited(yushan))
        XCTAssertEqual(store.summitedIDs, [])
        XCTAssertEqual(store.totalElevation, 0)
    }

    func testSummitsPersistAcrossStoreInstances() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = MountainStore(defaults: defaults, seedDemo: false)
        first.toggleSummit(MountainCatalog.yushan)
        first.toggleSummit(MountainCatalog.xueshan)
        first.toggleSummit(MountainCatalog.nanhu)

        let second = MountainStore(defaults: defaults, seedDemo: false)
        XCTAssertEqual(second.summitedIDs, ["yushan", "xueshan", "nanhu"])
        XCTAssertEqual(second.summitedCount, 3)
        XCTAssertEqual(second.totalElevation, 11580)
        XCTAssertEqual(second.progress, 0.3, accuracy: 0.0001)
        XCTAssertEqual(second.rank, .explorer)
        XCTAssertEqual(second.summitedMountains.map(\.id), ["yushan", "xueshan", "nanhu"])
    }

    func testCompletingEveryMountainUnlocksLegendRank() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = MountainStore(defaults: defaults, seedDemo: false)
        for mountain in MountainCatalog.all {
            XCTAssertTrue(store.toggleSummit(mountain))
        }
        XCTAssertEqual(store.summitedCount, 10)
        XCTAssertEqual(store.totalElevation, 32723)
        XCTAssertEqual(store.progress, 1, accuracy: 0.0001)
        XCTAssertEqual(store.rank, .legend)
        XCTAssertTrue(store.isAllCompleted)
    }

    func testStoredDataIsSanitizedAgainstCatalog() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set(["yushan", "ghost", "xueshan", "not-real"], forKey: "islandpeaks.summited.v1")
        defaults.set(["water", "jetpack", "backpack"], forKey: "islandpeaks.packed.v1")

        let store = MountainStore(defaults: defaults, seedDemo: false)
        XCTAssertEqual(store.summitedIDs, ["yushan", "xueshan"])
        XCTAssertEqual(store.summitedCount, 2)
        XCTAssertEqual(store.packedItemIDs, ["water", "backpack"])
    }

    func testCorruptedDefaultsFallBackToEmpty() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("not-an-array", forKey: "islandpeaks.summited.v1")
        defaults.set(12345, forKey: "islandpeaks.packed.v1")

        let store = MountainStore(defaults: defaults, seedDemo: false)
        XCTAssertTrue(store.summitedIDs.isEmpty)
        XCTAssertTrue(store.packedItemIDs.isEmpty)
    }

    func testPackingChecklistTogglePersistsAndCounts() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let items = GuideCatalog.packingItems
        let store = MountainStore(defaults: defaults, seedDemo: false)
        XCTAssertEqual(store.packedCount(in: items), 0)
        XCTAssertFalse(store.isPacked(items[0]))

        XCTAssertTrue(store.togglePacked(items[0]))
        XCTAssertTrue(store.isPacked(items[0]))
        XCTAssertEqual(store.packedCount(in: items), 1)

        let reloaded = MountainStore(defaults: defaults, seedDemo: false)
        XCTAssertTrue(reloaded.isPacked(items[0]))
        XCTAssertEqual(reloaded.packedCount(in: items), 1)

        XCTAssertFalse(reloaded.togglePacked(items[0]))
        XCTAssertEqual(reloaded.packedCount(in: items), 0)
    }

    func testSetAllPackedAndReset() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let items = GuideCatalog.packingItems
        let store = MountainStore(defaults: defaults, seedDemo: false)

        store.setAllPacked(items, packed: true)
        XCTAssertEqual(store.packedCount(in: items), items.count)
        XCTAssertEqual(store.packedItemIDs.count, items.count)

        store.setAllPacked(items, packed: false)
        XCTAssertEqual(store.packedCount(in: items), 0)
        XCTAssertTrue(store.packedItemIDs.isEmpty)
    }

    func testSummitsAndPackingDoNotInterfere() {
        let (defaults, suite) = makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = MountainStore(defaults: defaults, seedDemo: false)
        store.setAllPacked(packed: true)
        store.toggleSummit(MountainCatalog.data)

        XCTAssertEqual(store.summitedCount, 1)
        XCTAssertEqual(store.packedCount(), GuideCatalog.packingItems.count)

        store.toggleSummit(MountainCatalog.data)
        XCTAssertEqual(store.summitedCount, 0)
        XCTAssertEqual(store.packedCount(), GuideCatalog.packingItems.count)
    }
}
