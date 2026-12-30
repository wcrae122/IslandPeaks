import Foundation
import Observation

@Observable
final class MountainStore {
    private enum Keys {
        static let summited = "islandpeaks.summited.v1"
        static let packed = "islandpeaks.packed.v1"
    }

    private let defaults: UserDefaults
    private let validMountainIDs: Set<String>

    private(set) var summitedIDs: Set<String> {
        didSet { defaults.set(summitedIDs.sorted(), forKey: Keys.summited) }
    }

    var packedItemIDs: Set<String> {
        didSet { defaults.set(packedItemIDs.sorted(), forKey: Keys.packed) }
    }

    init(defaults: UserDefaults = .standard, seedDemo: Bool = true) {
        self.defaults = defaults
        self.validMountainIDs = Set(MountainCatalog.all.map(\.id))

        let saved = Set(defaults.stringArray(forKey: Keys.summited) ?? []).intersection(validMountainIDs)
        if saved.isEmpty, seedDemo, let seeded = DemoLaunch.seedSummits {
            self.summitedIDs = seeded.intersection(validMountainIDs)
        } else {
            self.summitedIDs = saved
        }

        let validItems = Set(GuideCatalog.packingItems.map(\.id))
        self.packedItemIDs = Set(defaults.stringArray(forKey: Keys.packed) ?? []).intersection(validItems)
    }

    // MARK: Summit journal

    var summitedCount: Int { summitedIDs.count }

    var summitedMountains: [Mountain] {
        MountainCatalog.all.filter { summitedIDs.contains($0.id) }
    }

    var progress: Double {
        HikePlanner.progress(summited: summitedIDs)
    }

    var totalElevation: Int {
        HikePlanner.totalElevation(summited: summitedIDs)
    }

    var rank: SummitRank {
        HikePlanner.rank(for: summitedCount)
    }

    var isAllCompleted: Bool {
        HikePlanner.isAllCompleted(summitedIDs)
    }

    func isSummited(_ mountain: Mountain) -> Bool {
        summitedIDs.contains(mountain.id)
    }

    /// 回傳切換後是否為「已完登」。
    @discardableResult
    func toggleSummit(_ mountain: Mountain) -> Bool {
        if summitedIDs.contains(mountain.id) {
            summitedIDs.remove(mountain.id)
            return false
        }
        summitedIDs.insert(mountain.id)
        return true
    }

    // MARK: Packing list

    func isPacked(_ item: PackingItem) -> Bool {
        packedItemIDs.contains(item.id)
    }

    func packedCount(in items: [PackingItem] = GuideCatalog.packingItems) -> Int {
        items.filter { packedItemIDs.contains($0.id) }.count
    }

    @discardableResult
    func togglePacked(_ item: PackingItem) -> Bool {
        if packedItemIDs.contains(item.id) {
            packedItemIDs.remove(item.id)
            return false
        }
        packedItemIDs.insert(item.id)
        return true
    }

    func setAllPacked(_ items: [PackingItem] = GuideCatalog.packingItems, packed: Bool) {
        if packed {
            packedItemIDs.formUnion(items.map(\.id))
        } else {
            packedItemIDs.subtract(items.map(\.id))
        }
    }
}
