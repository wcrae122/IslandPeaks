import Foundation

struct GuideStep: Identifiable, Hashable {
    let id: String
    let text: String
}

struct GuideTopic: Identifiable, Hashable {
    let id: String
    let title: String
    let symbol: String
    let accentHex: String
    let steps: [GuideStep]
}

struct PackingItem: Identifiable, Hashable {
    let id: String
    let name: String
    let note: String
    let symbol: String
    let isEssential: Bool
}

struct WebResource: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let symbol: String
    let urlString: String

    var url: URL? { URL(string: urlString) }
}

struct CommunityPost: Identifiable, Hashable {
    let id: String
    let author: String
    let title: String
    let fallbackAsset: String
    let remoteFile: String

    var remoteURL: URL? {
        URL(string: "https://raw.githubusercontent.com/wcrae122/IslandPeaks/main/docs/remote/\(remoteFile)")
    }
}

enum GuideCatalog {
    static let remotePhotoBase = "https://raw.githubusercontent.com/wcrae122/IslandPeaks/main/docs/remote/"

    static let topics: [GuideTopic] = [
        GuideTopic(
            id: "permit",
            title: "入山申請",
            symbol: "doc.text.magnifyingglass",
            accentHex: "2E7D6E",
            steps: [
                GuideStep(id: "permit-1", text: "國家公園入園證：玉山、雪霸、太魯閣多需申請，山屋床位通常要抽籤。"),
                GuideStep(id: "permit-2", text: "入山證與林道管制：依路線向警政署或林業及自然保育署申請。"),
                GuideStep(id: "permit-3", text: "投保登山險，並把行程、留守人與撤退計畫留給家人。")
            ]
        ),
        GuideTopic(
            id: "fitness",
            title: "體能與撤退",
            symbol: "figure.hiking",
            accentHex: "C56A35",
            steps: [
                GuideStep(id: "fitness-1", text: "行前負重爬坡訓練，目標是單日爬升 800 公尺仍能自在呼吸。"),
                GuideStep(id: "fitness-2", text: "午後雷雨與冬季結冰是兩大風險，出發前一定看天氣與路況。"),
                GuideStep(id: "fitness-3", text: "設定折返時間。時間到就回頭，登頂不是唯一的成功。")
            ]
        ),
        GuideTopic(
            id: "lnt",
            title: "無痕山林",
            symbol: "leaf.fill",
            accentHex: "5F8535",
            steps: [
                GuideStep(id: "lnt-1", text: "走在既有步道上，不抄捷徑，也不攀折或帶走任何自然物。"),
                GuideStep(id: "lnt-2", text: "垃圾與廚餘全部帶下山，不留衛生紙、果皮或廚餘。"),
                GuideStep(id: "lnt-3", text: "不餵食野生動物，食物收好，保持牠們原本的生活。")
            ]
        )
    ]

    static let packingItems: [PackingItem] = [
        PackingItem(id: "backpack", name: "登山背包與雨套", note: "依天數選擇 30–60 公升背包", symbol: "backpack.fill", isEssential: true),
        PackingItem(id: "water", name: "足夠飲水", note: "一日行程至少 1,500–2,500 ml", symbol: "waterbottle.fill", isEssential: true),
        PackingItem(id: "food", name: "行動糧與午餐", note: "高熱量、好入口、不需烹煮為主", symbol: "fork.knife", isEssential: true),
        PackingItem(id: "layers", name: "保暖中層與風雨衣", note: "高山洋蔥式穿法，防水外套必備", symbol: "cloud.rain.fill", isEssential: true),
        PackingItem(id: "headlamp", name: "頭燈與備用電池", note: "摸黑出發與延誤下山時的生命線", symbol: "flashlight.on.fill", isEssential: true),
        PackingItem(id: "navigation", name: "離線地圖與行動電源", note: "山區訊號不穩，先下載離線地圖", symbol: "map.fill", isEssential: true),
        PackingItem(id: "firstaid", name: "急救包與個人藥品", note: "OK 繃、止痛藥、個人常備用藥", symbol: "cross.case.fill", isEssential: true),
        PackingItem(id: "poles", name: "登山杖與護膝", note: "長下坡時能分擔膝蓋壓力", symbol: "figure.walk", isEssential: false)
    ]

    static let webResources: [WebResource] = [
        WebResource(id: "hike", title: "臺灣登山申請一站式服務網", subtitle: "入園、入山與山屋申請入口", symbol: "building.columns.fill", urlString: "https://hike.taiwan.gov.tw/"),
        WebResource(id: "ysnp", title: "玉山國家公園", subtitle: "玉山群峰路線、排雲山莊與最新公告", symbol: "mountain.2.fill", urlString: "https://www.ysnp.gov.tw/"),
        WebResource(id: "forest", title: "林業及自然保育署", subtitle: "國家森林遊樂區與自然保留區資訊", symbol: "tree.fill", urlString: "https://www.forest.gov.tw/")
    ]

    static let communityPosts: [CommunityPost] = [
        CommunityPost(id: "post-yushan", author: "黃庭富", title: "玉山主峰南壁", fallbackAsset: "yushan-1", remoteFile: "yushan-1.jpg"),
        CommunityPost(id: "post-nanhu", author: "B06612042", title: "南湖大山", fallbackAsset: "nanhu-1", remoteFile: "nanhu-1.jpg"),
        CommunityPost(id: "post-beidawu", author: "Brady7brady7", title: "北大武山雲海", fallbackAsset: "beidawu-1", remoteFile: "beidawu-1.jpg")
    ]
}
