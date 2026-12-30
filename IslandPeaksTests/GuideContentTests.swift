import XCTest
@testable import IslandPeaks

final class GuideContentTests: XCTestCase {
    private func isHexColor(_ value: String) -> Bool {
        value.count == 6 && UInt32(value, radix: 16) != nil
    }

    func testThreeGuideTopicsWithThreeStepsEach() {
        let topics = GuideCatalog.topics
        XCTAssertEqual(topics.count, 3)
        XCTAssertEqual(topics.map(\.id), ["permit", "fitness", "lnt"])
        XCTAssertEqual(Set(topics.map(\.id)).count, 3)
        XCTAssertEqual(Set(topics.map(\.title)).count, 3)
        for topic in topics {
            XCTAssertFalse(topic.title.isEmpty)
            XCTAssertFalse(topic.symbol.isEmpty)
            XCTAssertTrue(isHexColor(topic.accentHex), "\(topic.id) 的 accentHex 應為六碼十六進位")
            XCTAssertEqual(topic.steps.count, 3, "\(topic.title) 應有三個步驟")
            XCTAssertEqual(Set(topic.steps.map(\.id)).count, 3)
            for step in topic.steps {
                XCTAssertGreaterThanOrEqual(step.text.count, 15, "\(step.id) 的說明太短")
            }
        }
    }

    func testGuideTopicSymbolsAndIDsAreUnique() {
        XCTAssertEqual(Set(GuideCatalog.topics.map(\.symbol)).count, GuideCatalog.topics.count)
        let stepIDs = GuideCatalog.topics.flatMap { $0.steps.map(\.id) }
        XCTAssertEqual(Set(stepIDs).count, stepIDs.count)
        XCTAssertEqual(stepIDs.count, 9)
    }

    func testPackingListHasEightItemsAndSevenEssentials() {
        let items = GuideCatalog.packingItems
        XCTAssertEqual(items.count, 8)
        XCTAssertEqual(Set(items.map(\.id)).count, 8)
        XCTAssertEqual(Set(items.map(\.name)).count, 8)
        XCTAssertEqual(items.filter(\.isEssential).count, 7)
        XCTAssertEqual(items.filter { !$0.isEssential }.map(\.id), ["poles"])
        XCTAssertEqual(items.first?.id, "backpack")
        XCTAssertEqual(items.last?.id, "poles")
        for item in items {
            XCTAssertFalse(item.name.isEmpty)
            XCTAssertGreaterThanOrEqual(item.note.count, 8)
            XCTAssertFalse(item.symbol.isEmpty)
        }
    }

    func testWebResourcesAreHTTPSAndExpected() {
        let resources = GuideCatalog.webResources
        XCTAssertEqual(resources.count, 3)
        XCTAssertEqual(resources.map(\.id), ["hike", "ysnp", "forest"])
        for resource in resources {
            let url = resource.url
            XCTAssertNotNil(url, "\(resource.id) 的 URL 應可解析")
            XCTAssertEqual(url?.scheme, "https")
            XCTAssertFalse(resource.title.isEmpty)
            XCTAssertFalse(resource.subtitle.isEmpty)
            XCTAssertFalse(resource.symbol.isEmpty)
        }
        XCTAssertEqual(resources[0].url?.host, "hike.taiwan.gov.tw")
        XCTAssertEqual(resources[1].url?.host, "www.ysnp.gov.tw")
        XCTAssertEqual(resources[2].url?.host, "www.forest.gov.tw")
    }

    func testCommunityPostsUseRepositoryRemoteImages() {
        let posts = GuideCatalog.communityPosts
        XCTAssertEqual(posts.count, 3)
        XCTAssertEqual(Set(posts.map(\.id)).count, 3)
        XCTAssertEqual(Set(posts.map(\.remoteFile)).count, 3)
        for post in posts {
            XCTAssertFalse(post.author.isEmpty)
            XCTAssertFalse(post.title.isEmpty)
            XCTAssertTrue(post.remoteFile.hasSuffix(".jpg"))
            let url = post.remoteURL
            XCTAssertNotNil(url)
            XCTAssertEqual(url?.host, "raw.githubusercontent.com")
            XCTAssertEqual(url?.scheme, "https")
            XCTAssertTrue(url?.absoluteString.contains("/wcrae122/IslandPeaks/main/docs/remote/") == true)
            XCTAssertTrue(GuideCatalog.remotePhotoBase.hasPrefix("https://raw.githubusercontent.com/wcrae122/IslandPeaks/main/docs/remote/"))
        }
        XCTAssertEqual(posts[0].fallbackAsset, "yushan-1")
        XCTAssertEqual(posts[1].fallbackAsset, "nanhu-1")
        XCTAssertEqual(posts[2].fallbackAsset, "beidawu-1")
    }

    func testDemosHaveDeterministicDefaults() {
        XCTAssertEqual(AppTab.allCases.map(\.rawValue), ["explore", "peaks", "gallery", "basecamp", "journal"])
        XCTAssertEqual(Set(AppTab.allCases.map(\.title)).count, 5)
        XCTAssertEqual(Set(AppTab.allCases.map(\.symbol)).count, 5)
        XCTAssertEqual(PhotoLook.allCases.map(\.rawValue), ["natural", "film", "mist"])
        XCTAssertEqual(PhotoLook.allCases.map(\.name), ["原色", "底片", "霧林"])
        XCTAssertEqual(Set(PhotoLook.allCases.map(\.symbol)).count, 3)
    }
}
