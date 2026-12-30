import Foundation

// MARK: - Supporting value types

enum MountainRange: String, CaseIterable, Identifiable, Codable, Hashable {
    case central, snow, yushan, alishan, coastal

    var id: String { rawValue }

    var name: String {
        switch self {
        case .central: "中央山脈"
        case .snow: "雪山山脈"
        case .yushan: "玉山山脈"
        case .alishan: "阿里山山脈"
        case .coastal: "海岸山脈"
        }
    }

    var englishName: String {
        switch self {
        case .central: "Central Range"
        case .snow: "Snow Range"
        case .yushan: "Yushan Range"
        case .alishan: "Alishan Range"
        case .coastal: "Coastal Range"
        }
    }

    var symbol: String {
        switch self {
        case .central: "mountain.2.fill"
        case .snow: "snowflake"
        case .yushan: "crown.fill"
        case .alishan: "tree.fill"
        case .coastal: "water.waves"
        }
    }

    var summary: String {
        switch self {
        case .central: "台灣最長的山脈，百岳大多集中在這裡。"
        case .snow: "冰河刻出的圈谷與聖稜線，是台灣高山最經典的風景。"
        case .yushan: "玉山主峰坐鎮，台灣最高的山脈。"
        case .alishan: "雲霧、檜木與小火車，山脈最高峰是大塔山。"
        case .coastal: "板塊擠壓出的年輕山脈，緊鄰太平洋與花東縱谷。"
        }
    }
}

struct MountainPhoto: Identifiable, Hashable {
    let id: String        // asset name
    let caption: String
    let credit: String
    let license: String
}

struct MountainHighlight: Identifiable, Hashable {
    let id: String
    let title: String
    let detail: String
    let symbol: String

    init(_ id: String, _ title: String, _ detail: String, _ symbol: String) {
        self.id = id
        self.title = title
        self.detail = detail
        self.symbol = symbol
    }
}

struct RouteStop: Identifiable, Hashable {
    let id: String
    let name: String
    let elevation: Int
    let day: Int
    let note: String

    init(_ name: String, _ elevation: Int, day: Int, _ note: String) {
        self.id = name
        self.name = name
        self.elevation = elevation
        self.day = day
        self.note = note
    }
}

// MARK: - Mountain

struct Mountain: Identifiable, Hashable {
    let id: String
    let name: String
    let englishName: String
    let elevation: Int
    let range: MountainRange
    let location: String
    let badge: String
    let tagline: String
    let summary: String
    let story: [String]
    let highlights: [MountainHighlight]
    let route: [RouteStop]
    let days: Int
    let distanceKm: Double
    let difficulty: Int          // 1...5
    let bestSeason: String
    let water: String
    let permit: String
    let gallery: [MountainPhoto]
    let wikiURL: URL
    let accentHex: String

    var coverAsset: String { gallery.first?.id ?? "\(id)-1" }

    var elevationText: String {
        ElevationFormat.string(elevation)
    }

    var distanceText: String {
        String(format: "約 %.1f km", distanceKm)
    }

    var daysText: String {
        days == 1 ? "1 天" : "\(days) 天"
    }

    var difficultyText: String {
        switch difficulty {
        case 1: "親子級"
        case 2: "入門級"
        case 3: "進階級"
        case 4: "挑戰級"
        default: "王者級"
        }
    }

    var difficultyStars: String {
        String(repeating: "★", count: max(1, min(difficulty, 5))) + String(repeating: "☆", count: max(0, 5 - max(1, min(difficulty, 5))))
    }

    var shareText: String {
        "\(name)（\(elevationText) m）｜\(badge)。\(tagline) —— 島峰誌 Island Peaks"
    }
}

// MARK: - Catalog

enum MountainCatalog {
    static let all: [Mountain] = [
        yushan, xueshan, nanhu, qilai, dabajian, hehuan, shimen, beidawu, data, xingang
    ]

    static let featuredIDs = ["yushan", "xueshan", "nanhu", "beidawu"]

    static var featured: [Mountain] {
        featuredIDs.compactMap(mountain(id:))
    }

    static func mountain(id: String) -> Mountain? {
        all.first { $0.id == id }
    }

    static func mountains(in range: MountainRange) -> [Mountain] {
        all.filter { $0.range == range }
    }

    static var ranges: [MountainRange] {
        MountainRange.allCases.filter { range in all.contains { $0.range == range } }
    }

    private static func photo(_ id: String, _ caption: String, _ credit: String, _ license: String) -> MountainPhoto {
        MountainPhoto(id: id, caption: caption, credit: credit, license: license)
    }

    private static func wiki(_ title: String) -> URL {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "zh.wikipedia.org"
        components.path = "/wiki/\(title)"
        return components.url ?? URL(string: "https://zh.wikipedia.org")!
    }

    // MARK: 玉山主峰

    static let yushan = Mountain(
        id: "yushan",
        name: "玉山主峰",
        englishName: "Yushan Main Peak",
        elevation: 3952,
        range: .yushan,
        location: "南投縣信義鄉・高雄市桃源區・嘉義縣阿里山鄉",
        badge: "台灣第一高峰",
        tagline: "站上東北亞最高點，看群山在腳下沉默。",
        summary: "玉山主峰標高 3,952 公尺，是台灣第一高峰，也是東北亞最高峰。山頂視野遼闊，天氣晴朗時可遠望中央山脈、阿里山山脈，甚至太平洋。",
        story: [
            "玉山之名來自冬季積雪時，山巔潔白如玉。從塔塔加登山口出發，前段走在杉林與冷杉之間，最後 2.4 公里的碎石坡與鐵鍊，才是真正靠近山頂的時刻。",
            "多數山友會在排雲山莊住一晚，凌晨兩點半摸黑出發，趕在日出前站上主峰。當太陽從東側稜線升起，腳下的雲海慢慢被染成金色，那段陡上的碎石坡，突然都值得了。"
        ],
        highlights: [
            MountainHighlight("yushan-h1", "台灣第一高峰", "3,952 公尺，東北亞最高峰。", "crown.fill"),
            MountainHighlight("yushan-h2", "碎石坡與鐵鍊", "最後 400 公尺手腳並用，注意落石。", "figure.climbing"),
            MountainHighlight("yushan-h3", "排雲山莊", "海拔 3,402 公尺，多數山友的中繼站。", "house.fill"),
            MountainHighlight("yushan-h4", "日出與雲海", "凌晨出發，在主峰迎接第一道金光。", "sunrise.fill")
        ],
        route: [
            RouteStop("塔塔加登山口", 2610, day: 1, "玉山登山口，海拔約 2,610 公尺。"),
            RouteStop("孟祿亭", 2838, day: 1, "前段緩上，是暖身與調整呼吸的起點。"),
            RouteStop("排雲山莊", 3402, day: 1, "住宿點，需事先申請床位。"),
            RouteStop("玉山主峰", 3952, day: 2, "凌晨出發，趕在日出前登頂。")
        ],
        days: 2,
        distanceKm: 21.8,
        difficulty: 3,
        bestSeason: "3–5 月、10–12 月",
        water: "排雲山莊可取水，沿途無穩定水源",
        permit: "玉山國家公園入園證；排雲山莊床位需抽籤",
        gallery: [
            photo("yushan-1", "玉山主峰南壁，藍天之下更顯巍峨。", "黃庭富", "CC BY-SA 4.0"),
            photo("yushan-2", "晨光中的玉山主峰與東側稜線。", "Grantabc99", "CC BY-SA 4.0"),
            photo("yushan-3", "夕照把玉山主峰染成金橘色。", "Chunteh", "CC BY-SA 3.0")
        ],
        wikiURL: wiki("玉山"),
        accentHex: "2E7D6E"
    )

    // MARK: 雪山主峰

    static let xueshan = Mountain(
        id: "xueshan",
        name: "雪山主峰",
        englishName: "Xueshan Main Peak",
        elevation: 3886,
        range: .snow,
        location: "苗栗縣泰安鄉・台中市和平區",
        badge: "台灣第二高峰",
        tagline: "走進冰河圈谷，台灣也有自己的阿爾卑斯。",
        summary: "雪山主峰標高 3,886 公尺，是台灣第二高峰。冰河時期留下的圈谷、玉山圓柏與黑森林，讓這條路線成為台灣高山最像歐洲阿爾卑斯的地方。",
        story: [
            "雪山東峰線是許多人第一次過夜的高山行程。從雪山登山口起登，經過七卡山莊、哭坡與雪山東峰，夜宿三六九山莊，隔天再穿過黑森林，走進雪山一號圈谷。",
            "圈谷是冰河遺留下的冰斗地形，站在谷底往上看，四周岩壁像一座巨大的圓形劇場。每年四到六月，玉山杜鵑與紅毛杜鵑接力盛開，把灰白色的圈谷染上一層粉紅。"
        ],
        highlights: [
            MountainHighlight("xueshan-h1", "雪山一號圈谷", "冰河遺跡，台灣最經典的冰斗地形。", "circle.hexagongrid.fill"),
            MountainHighlight("xueshan-h2", "哭坡", "短短一段陡上，是雪東線最著名的試煉。", "figure.hiking"),
            MountainHighlight("xueshan-h3", "黑森林", "冷杉純林，午後容易起霧，注意路標。", "tree.fill"),
            MountainHighlight("xueshan-h4", "玉山圓柏", "強風吹出的風剪樹，是高山上的綠色雕塑。", "leaf.fill")
        ],
        route: [
            RouteStop("雪山登山口", 2140, day: 1, "管制站旁起登，需查驗入園證。"),
            RouteStop("七卡山莊", 2463, day: 1, "距離登山口 2 公里，適合短暫休息。"),
            RouteStop("雪山東峰", 3201, day: 1, "過哭坡後的第一座百岳，視野極佳。"),
            RouteStop("三六九山莊", 3100, day: 1, "雪東線主要住宿點，需事先申請。"),
            RouteStop("雪山主峰", 3886, day: 2, "經黑森林與圈谷，山頂展望遼闊。")
        ],
        days: 2,
        distanceKm: 21.8,
        difficulty: 3,
        bestSeason: "4–6 月（杜鵑花季）、10–11 月",
        water: "七卡山莊、三六九山莊可取水",
        permit: "雪霸國家公園入園證、入山證；山屋床位需抽籤",
        gallery: [
            photo("xueshan-1", "雪山主峰與藍天，山頂可見裸露岩層。", "Peellden", "CC BY-SA 3.0"),
            photo("xueshan-2", "從雪山主峰俯瞰雪山一號圈谷。", "Kf047423", "CC BY-SA 4.0"),
            photo("xueshan-3", "雪山主峰南側的玉山圓柏白木林。", "Alfafa7", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("雪山 (台灣)"),
        accentHex: "3C6E9F"
    )

    // MARK: 南湖大山

    static let nanhu = Mountain(
        id: "nanhu",
        name: "南湖大山",
        englishName: "Nanhu Mountain",
        elevation: 3742,
        range: .central,
        location: "台中市和平區",
        badge: "帝王之山",
        tagline: "五岩峰、圈谷與大王的氣場，走過一次就難忘。",
        summary: "南湖大山標高 3,742 公尺，是中央山脈北段最高峰，因山勢寬厚、氣勢恢宏而被稱為「帝王之山」。南湖圈谷、五岩峰與審馬陣草原，是這條路線最迷人的四段風景。",
        story: [
            "南湖大山不是一座能輕鬆抵達的山。從勝光登山口出發，至少要安排四天，經過多加屯山、雲稜山屋與審馬陣草原，再手腳並用地攀過五岩峰，才能住進南湖圈谷山屋。",
            "隔天輕裝登頂，站在山頂回望圈谷與太平洋，會明白為什麼有人說「南湖大山是台灣最美的高山」。這裡的地形壯闊，天氣變化也快，行前體能訓練與撤退計畫一樣重要。"
        ],
        highlights: [
            MountainHighlight("nanhu-h1", "南湖圈谷", "上、下圈谷兩座冰斗，山屋就藏在谷底。", "circle.hexagongrid.fill"),
            MountainHighlight("nanhu-h2", "五岩峰", "裸露岩稜需拉繩通過，雨天濕滑要特別小心。", "figure.climbing"),
            MountainHighlight("nanhu-h3", "審馬陣草原", "廣闊的高山草坡，運氣好還能遇見水鹿。", "leaf.fill"),
            MountainHighlight("nanhu-h4", "南湖東峰", "圈谷旁的另一座百岳，展望同樣震撼。", "mountain.2.fill")
        ],
        route: [
            RouteStop("勝光登山口", 1850, day: 1, "產業道路旁的登山口，附近可停車。"),
            RouteStop("雲稜山屋", 2615, day: 1, "第一天住宿點，需事先申請。"),
            RouteStop("審馬陣草原", 3140, day: 2, "越過草原後，五岩峰就在眼前。"),
            RouteStop("南湖圈谷山屋", 3360, day: 2, "上下圈谷之間的山屋，取水方便。"),
            RouteStop("南湖大山", 3742, day: 3, "輕裝登頂，回望帝王之山的圈谷。")
        ],
        days: 4,
        distanceKm: 43.2,
        difficulty: 5,
        bestSeason: "5–6 月、10–11 月",
        water: "雲稜山屋、南湖圈谷山屋可取水",
        permit: "雪霸國家公園入園證；山屋床位需抽籤",
        gallery: [
            photo("nanhu-1", "南湖大山雄踞中央山脈，山勢厚實。", "B06612042", "CC BY-SA 4.0"),
            photo("nanhu-2", "南湖大山與周邊稜線，岩峰層層相疊。", "Peellden", "CC BY-SA 3.0"),
            photo("nanhu-3", "南湖圈谷，冰河時期留下的冰斗地形。", "原住民族委員會原住民族文化發展中心", "CC BY 3.0")
        ],
        wikiURL: wiki("南湖大山"),
        accentHex: "7A5A9B"
    )

    // MARK: 大霸尖山

    static let dabajian = Mountain(
        id: "dabajian",
        name: "大霸尖山",
        englishName: "Dabajian Mountain",
        elevation: 3492,
        range: .snow,
        location: "苗栗縣泰安鄉・新竹縣尖石鄉",
        badge: "世紀奇峰",
        tagline: "站在酒桶狀的岩峰前，人類顯得特別謙卑。",
        summary: "大霸尖山標高 3,492 公尺，山形像一座巨大的酒桶，泰雅族與賽夏族都視為聖山，因此有「世紀奇峰」的美名。與小霸尖山、聖稜線同框的畫面，是台灣高山最經典的構圖之一。",
        story: [
            "傳統的九九山莊路線，從觀霧大鹿林道東線出發，踢完漫長的林道抵達馬達拉溪登山口，再陡上 4 公里到九九山莊。隔天摸黑出發，來回大霸尖山與小霸尖山。",
            "大霸尖山頂的攀岩路段目前多數山友只走到霸基，近距離仰望這座岩峰，更能感受它的巨大。回程別忘了在加利山與伊澤山展望點停留，把聖稜線一次收進眼裡。"
        ],
        highlights: [
            MountainHighlight("dabajian-h1", "世紀奇峰", "酒桶狀岩峰，泰雅族與賽夏族的聖山。", "crown.fill"),
            MountainHighlight("dabajian-h2", "小霸尖山", "山頂展望極佳，可近距離仰望大霸。", "mountain.2.fill"),
            MountainHighlight("dabajian-h3", "九九山莊", "海拔 2,699 公尺，大霸線的主要住宿點。", "house.fill"),
            MountainHighlight("dabajian-h4", "聖稜線", "從大霸延伸到雪山，台灣最著名的高山稜線。", "point.topleft.down.to.point.bottomright.curvepath.fill")
        ],
        route: [
            RouteStop("觀霧大鹿林道東線", 1900, day: 1, "林道全長約 19 公里，需申請通行。"),
            RouteStop("馬達拉溪登山口", 1750, day: 1, "林道終點，陡上 4 公里到九九山莊。"),
            RouteStop("九九山莊", 2699, day: 1, "住宿點，需事先申請床位。"),
            RouteStop("大霸尖山", 3492, day: 2, "多數山友走到霸基，近距離仰望岩峰。"),
            RouteStop("小霸尖山", 3418, day: 2, "回程順訪，山頂可俯瞰大霸與聖稜線。")
        ],
        days: 3,
        distanceKm: 58.0,
        difficulty: 4,
        bestSeason: "5–10 月",
        water: "九九山莊可取水，林道沿途水源不穩",
        permit: "雪霸國家公園入園證、入山證；大鹿林道東線通行證",
        gallery: [
            photo("dabajian-1", "大霸尖山與小霸尖山同框，酒桶狀岩峰十分醒目。", "Peellden", "CC BY-SA 3.0"),
            photo("dabajian-2", "近看大霸尖山，裸露岩壁拔地而起。", "Peellden", "CC BY-SA 3.0"),
            photo("dabajian-3", "空拍大霸尖山與聖稜線。", "Chunyuanliu", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("大霸尖山"),
        accentHex: "A06A2C"
    )

    // MARK: 奇萊主山

    static let qilai = Mountain(
        id: "qilai",
        name: "奇萊主山",
        englishName: "Qilai Main Peak",
        elevation: 3560,
        range: .central,
        location: "南投縣仁愛鄉・花蓮縣秀林鄉",
        badge: "黑色奇萊",
        tagline: "不是因為山是黑的，而是午後雲霧總來得又快又急。",
        summary: "奇萊主山標高 3,560 公尺，與奇萊北峰合稱「黑色奇萊」。這裡曾是台灣山難最多的區域之一，如今路標與山屋完善，但多變的天氣仍然提醒每位山友：準時撤退，比登頂更重要。",
        story: [
            "從合歡山滑雪山莊旁的登山口出發，一路下切到黑水塘山屋與成功山屋，再陡上稜線。回程要從谷底爬回松雪樓，是奇萊線最讓人印象深刻的最後一哩路。",
            "奇萊主山山頂是一片開闊的草原，向北可望奇萊北峰，向東是花蓮的雲海。午後雷雨與強風是這裡的日常，行程安排上，盡量把主峰與北峰放在上午完成。"
        ],
        highlights: [
            MountainHighlight("qilai-h1", "奇萊主山", "山頂草原開闊，可遠望奇萊北峰與花東雲海。", "mountain.2.fill"),
            MountainHighlight("qilai-h2", "奇萊北峰", "黑色奇萊最具代表性的尖峭山頭。", "triangle.fill"),
            MountainHighlight("qilai-h3", "成功山屋", "位於溪谷旁，是主峰與北峰路線的中繼站。", "house.fill"),
            MountainHighlight("qilai-h4", "紅毛杜鵑", "春末夏初盛開，為黑色山稜添上粉紅。", "camera.macro")
        ],
        route: [
            RouteStop("滑雪山莊登山口", 3100, day: 1, "合歡山區起登，先一路下切。"),
            RouteStop("黑水塘山屋", 2750, day: 1, "谷地中的避風處，可取水。"),
            RouteStop("成功山屋", 2860, day: 1, "主要住宿點，需事先申請。"),
            RouteStop("奇萊山屋", 3300, day: 2, "上稜線後的重要中繼點。"),
            RouteStop("奇萊主山", 3560, day: 2, "山頂草原展望極佳，午後易起霧。")
        ],
        days: 3,
        distanceKm: 30.6,
        difficulty: 4,
        bestSeason: "10–12 月、3–4 月",
        water: "黑水塘山屋、成功山屋可取水",
        permit: "太魯閣國家公園入園證、入山證；山屋床位需抽籤",
        gallery: [
            photo("qilai-1", "奇萊主山，黑色奇萊的峻峭山勢。", "A22605728", "CC BY-SA 4.0"),
            photo("qilai-2", "從遠處眺望奇萊主山。", "Peellden", "CC BY-SA 3.0"),
            photo("qilai-3", "紅毛杜鵑盛開時遠眺奇萊北峰。", "KundeLin", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("奇萊主山"),
        accentHex: "4B5563"
    )

    // MARK: 合歡主峰

    static let hehuan = Mountain(
        id: "hehuan",
        name: "合歡主峰",
        englishName: "Hehuan Main Peak",
        elevation: 3417,
        range: .central,
        location: "南投縣仁愛鄉",
        badge: "最親民的百岳",
        tagline: "開車就能到登山口，把中央山脈的遼闊一次看夠。",
        summary: "合歡主峰標高 3,417 公尺，登山口就在台14甲線路旁，步道平緩、來回約兩小時，是最容易親近的台灣百岳。視野遼闊，日出、日落與銀河都是這裡的招牌。",
        story: [
            "合歡主峰步道全長約 1.8 公里，沿著舊有戰備道路之字形緩上，沿途沒有困難地形，卻有超過 3,000 公尺的高山視野。冬季路面結冰時，仍需穿著冰爪並注意保暖。",
            "傍晚時分，太陽從中央山脈的稜線後方落下，把整片箭竹草原染成金色。入夜後光害低，這裡也是台灣最容易拍到銀河的百岳之一。"
        ],
        highlights: [
            MountainHighlight("hehuan-h1", "平緩易親近", "來回約 2 小時，適合第一次上高山。", "figure.walk"),
            MountainHighlight("hehuan-h2", "武嶺觀景", "台灣公路最高點就在附近，視野遼闊。", "road.lanes"),
            MountainHighlight("hehuan-h3", "日落與銀河", "午後金色草原與夜晚星空都值得留下。", "moon.stars.fill"),
            MountainHighlight("hehuan-h4", "高山草原", "箭竹林與冷杉林交界，注意保暖。", "leaf.fill")
        ],
        route: [
            RouteStop("合歡主峰登山口", 3275, day: 1, "台14甲線路旁，設有停車空間。"),
            RouteStop("稜線觀景點", 3350, day: 1, "視野開闊，可眺望合歡東峰與奇萊。"),
            RouteStop("合歡主峰", 3417, day: 1, "山頂設有基石，原路折返。")
        ],
        days: 1,
        distanceKm: 3.6,
        difficulty: 1,
        bestSeason: "全年；冬季結冰需冰爪與保暖裝備",
        water: "沿途無水源，請自備飲水",
        permit: "一般步道，免入園證；行前查詢公路與天氣管制",
        gallery: [
            photo("hehuan-1", "合歡主峰的金黃色高山草原。", "Luws", "CC BY-SA 4.0"),
            photo("hehuan-2", "合歡主峰步道與層層山巒。", "Kevin19701228", "CC BY-SA 4.0"),
            photo("hehuan-3", "合歡山區翠綠的高山草原。", "Zairon", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("合歡主峰"),
        accentHex: "B7792F"
    )

    // MARK: 石門山

    static let shimen = Mountain(
        id: "shimen",
        name: "石門山",
        englishName: "Shimen Mountain",
        elevation: 3237,
        range: .central,
        location: "南投縣仁愛鄉・花蓮縣秀林鄉",
        badge: "最短百岳",
        tagline: "三十分鐘登頂，卻能看見一生難忘的中央山脈。",
        summary: "石門山標高 3,237 公尺，是台灣百岳中最容易登頂的一座。登山口位於台14甲線旁，步道全長不到 1 公里，視野卻橫跨中央山脈與合歡群峰。",
        story: [
            "石門山位於合歡山莊與松雪樓附近，因山稜兩側分別是立霧溪與大甲溪的集水區，形成分水嶺的地形。步道沿著稜線修築，坡度平緩，慢慢走約 30 分鐘就能抵達山頂。",
            "山頂有一顆三等三角點，天氣好時可以看見奇萊連峰、合歡東峰與屏風山。清晨來看日出，或傍晚來等雲海，都是這座「最短百岳」最奢侈的享受。"
        ],
        highlights: [
            MountainHighlight("shimen-h1", "最短百岳", "步道不到 1 公里，來回約 1 小時。", "figure.walk"),
            MountainHighlight("shimen-h2", "分水嶺", "一側流向立霧溪，一側流向大甲溪。", "arrow.triangle.branch"),
            MountainHighlight("shimen-h3", "合歡群峰", "山頂可望奇萊、合歡東峰與屏風山。", "mountain.2.fill"),
            MountainHighlight("shimen-h4", "日出雲海", "清晨與傍晚的光線最有戲劇感。", "sunrise.fill")
        ],
        route: [
            RouteStop("石門山登山口", 3237, day: 1, "台14甲線旁，設有解說牌。"),
            RouteStop("石門山", 3237, day: 1, "三等三角點，原路折返。")
        ],
        days: 1,
        distanceKm: 1.6,
        difficulty: 1,
        bestSeason: "全年；冬季注意結冰與強風",
        water: "沿途無水源，請自備飲水",
        permit: "一般步道，免入園證；行前查詢公路與天氣管制",
        gallery: [
            photo("shimen-1", "石門山步道沿著稜線通往山頂。", "lienyuan lee", "CC BY 3.0"),
            photo("shimen-2", "合歡山區的雲影與盤山公路。", "PS Liu", "CC0"),
            photo("shimen-3", "石門山日落，雲隙間透出金光。", "Luws", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("石門山 (南投縣)"),
        accentHex: "3F7D58"
    )

    // MARK: 北大武山

    static let beidawu = Mountain(
        id: "beidawu",
        name: "北大武山",
        englishName: "North Dawu Mountain",
        elevation: 3092,
        range: .central,
        location: "屏東縣泰武鄉・台東縣金峰鄉",
        badge: "南台灣屏障",
        tagline: "雲海在腳邊翻滾，南國的山也能如此壯闊。",
        summary: "北大武山標高 3,092 公尺，是中央山脈南段最高峰，也是排灣族與魯凱族的聖山。它與玉山、雪山、秀姑巒山、南湖大山並列台灣五岳，雲海、日出與鐵杉林是最大看點。",
        story: [
            "北大武山步道從新登山口起登，前段走在林蔭與產業道路之間，經過舊登山口後開始陡上，夜宿檜谷山莊。山莊旁的喜多麗斷崖是看雲海與夕陽的絕佳位置。",
            "隔天凌晨輕裝出發，穿過鐵杉林與箭竹草原，約四小時登上北大武山。山頂腹地不大，卻能同時看到中央山脈南段與東海岸，天氣好時甚至能遠望蘭嶼。"
        ],
        highlights: [
            MountainHighlight("beidawu-h1", "雲海與日出", "喜多麗斷崖是南台灣最著名的雲海觀景點。", "cloud.sun.fill"),
            MountainHighlight("beidawu-h2", "檜谷山莊", "海拔 2,150 公尺，北大武線的主要住宿點。", "house.fill"),
            MountainHighlight("beidawu-h3", "鐵杉林", "姿態蒼勁的鐵杉，是北大武山的招牌風景。", "tree.fill"),
            MountainHighlight("beidawu-h4", "台灣五岳", "與玉山、雪山、秀姑巒山、南湖大山齊名。", "crown.fill")
        ],
        route: [
            RouteStop("新登山口", 1200, day: 1, "海拔最低的起點，沿途有產業道路。"),
            RouteStop("舊登山口", 1550, day: 1, "管制站，需查驗入山證件。"),
            RouteStop("檜谷山莊", 2150, day: 1, "住宿點，需事先申請床位。"),
            RouteStop("喜多麗斷崖", 2250, day: 1, "看夕陽與雲海的絕佳位置。"),
            RouteStop("北大武山", 3092, day: 2, "凌晨輕裝出發，山頂可遠望東海岸。")
        ],
        days: 2,
        distanceKm: 22.0,
        difficulty: 4,
        bestSeason: "10–4 月",
        water: "檜谷山莊可取水，尾稜水源不穩",
        permit: "林業及自然保育署入山證；檜谷山莊床位需抽籤",
        gallery: [
            photo("beidawu-1", "北大武山雲海，雲層像海浪般翻湧。", "Brady7brady7", "CC BY-SA 4.0"),
            photo("beidawu-2", "北大武山日出，鐵杉剪影映著霞光。", "Brady7brady7", "CC BY-SA 4.0"),
            photo("beidawu-3", "北大武山壯闊的稜線與雲瀑。", "Huang Chung Yu", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("北大武山"),
        accentHex: "9A4E6B"
    )

    // MARK: 大塔山

    static let data = Mountain(
        id: "data",
        name: "大塔山",
        englishName: "Datashan",
        elevation: 2663,
        range: .alishan,
        location: "嘉義縣阿里山鄉",
        badge: "阿里山山脈最高峰",
        tagline: "阿里山不只有日出和小火車，還有台灣特有種的森林。",
        summary: "大塔山標高 2,663 公尺，是阿里山山脈最高峰，也是台灣小百岳之一。步道從沼平車站出發，沿著塔山稜線前行，沿途可見台灣一葉蘭、檜木林與阿里山森林鐵路。",
        story: [
            "大塔山步道前段與眠月線共線，走在廢棄鐵道與森林之間，腳下是阿里山森林鐵路的木棧橋與隧道。進入塔山步道後一路緩上，最後一段陡坡登上山頂。",
            "山頂設有觀景平台，可俯瞰阿里山森林遊樂區、遠望玉山山脈。這裡也是台灣一葉蘭的重要棲地，春末上山時，記得放慢腳步，留意岩壁上的粉紅色花朵。"
        ],
        highlights: [
            MountainHighlight("data-h1", "阿里山山脈最高峰", "2,663 公尺，台灣小百岳之一。", "crown.fill"),
            MountainHighlight("data-h2", "塔山步道", "沿著稜線前進，可俯瞰阿里山遊樂區。", "figure.hiking"),
            MountainHighlight("data-h3", "台灣一葉蘭", "春末盛開，是阿里山珍貴的原生蘭花。", "camera.macro"),
            MountainHighlight("data-h4", "帝雉", "台灣特有種，常在林道旁悠閒散步。", "bird.fill")
        ],
        route: [
            RouteStop("沼平車站", 2274, day: 1, "阿里山森林鐵路沼平線終點。"),
            RouteStop("塔山步道入口", 2300, day: 1, "與眠月線共線，沿途有木棧橋。"),
            RouteStop("大塔山觀景平台", 2600, day: 1, "最後一段陡上，設有解說牌。"),
            RouteStop("大塔山", 2663, day: 1, "山頂有觀景平台，可遠望玉山。")
        ],
        days: 1,
        distanceKm: 10.6,
        difficulty: 2,
        bestSeason: "3–5 月、9–11 月",
        water: "沿途無穩定水源，請自備飲水",
        permit: "進入阿里山國家森林遊樂區需購票；部分區域依林業及自然保育署公告申請",
        gallery: [
            photo("data-1", "阿里山山脈層層疊疊的綠色山巒。", "lienyuan lee", "CC BY 3.0"),
            photo("data-2", "往塔山方向的公路與遠山。", "lienyuan lee", "CC BY 3.0"),
            photo("data-3", "塔山森林裡的台灣特有種帝雉。", "LinChunShan", "CC BY-SA 4.0")
        ],
        wikiURL: wiki("大塔山"),
        accentHex: "4F7A3A"
    )

    // MARK: 新港山

    static let xingang = Mountain(
        id: "xingang",
        name: "新港山",
        englishName: "Xingang Mountain",
        elevation: 1682,
        range: .coastal,
        location: "花蓮縣富里鄉・台東縣成功鎮",
        badge: "海岸山脈最高峰",
        tagline: "少人拜訪的東海岸最高點，站在稜線上看太平洋。",
        summary: "新港山又名麻荖漏山，標高 1,682 公尺，是海岸山脈最高峰。這裡不是百岳，路徑原始、人煙稀少，卻能一次看見花東縱谷、海岸山脈與太平洋三種地景。",
        story: [
            "新港山的路徑從富里一帶的產業道路進入，沿途是次生林、竹林與盤根錯節的泥土路。部分路段需要拉繩與辨認路條，建議與熟悉路況的山友同行，並下載離線地圖。",
            "山頂沒有豪華的觀景台，只有一顆基石與穿透樹林的視野。也正因為如此，新港山保留了東海岸山脈最原始的樣貌：安靜、潮濕，而且充滿生命力。"
        ],
        highlights: [
            MountainHighlight("xingang-h1", "海岸山脈最高峰", "1,682 公尺，少人拜訪的冷門山頭。", "crown.fill"),
            MountainHighlight("xingang-h2", "板塊交界", "歐亞板塊與菲律賓海板塊擠壓出的年輕山脈。", "arrow.triangle.merge"),
            MountainHighlight("xingang-h3", "花東縱谷", "稜線上可俯瞰縱谷與海岸線。", "water.waves"),
            MountainHighlight("xingang-h4", "原始林相", "路徑原始，需具備基本判圖與拉繩經驗。", "tree.fill")
        ],
        route: [
            RouteStop("富里產業道路", 500, day: 1, "步道入口不明顯，需下載離線地圖。"),
            RouteStop("稜線岔路", 1100, day: 1, "沿路條與離線地圖確認方向。"),
            RouteStop("新港山", 1682, day: 1, "山頂基石位於林間，原路折返。")
        ],
        days: 1,
        distanceKm: 12.0,
        difficulty: 3,
        bestSeason: "11–4 月",
        water: "沿途無穩定水源，請自備足夠飲水",
        permit: "林業及自然保育署入山證；路徑原始，建議結伴並聘請嚮導",
        gallery: [
            photo("xingang-1", "海岸山脈的綠色丘陵與縱谷。", "Fred Hsu", "CC BY-SA 3.0"),
            photo("xingang-2", "海岸山脈靠近太平洋一側的景色。", "lienyuan lee", "CC BY 3.0"),
            photo("xingang-3", "從高處遠望海岸山脈與東部縱谷。", "Fred Hsu", "CC BY-SA 3.0")
        ],
        wikiURL: wiki("新港大山"),
        accentHex: "2B7A8B"
    )
}
