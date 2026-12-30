# 島峰誌 IslandPeaks｜結合酷炫動畫效果的 SwiftUI 電子書 App

> 對應「#88 使用 SwiftUI 製作結合酷炫動畫效果的電子書 App」。
> 一本可以翻頁、可以按讚收藏、可以看影片與網頁的**台灣山岳電子書**：收錄 10 座山岳、5 條山脈、30 張免費授權實景照片，以及 4 種完登徽章等級。

**島峰誌**把台灣的山做成一本互動電子書：從首頁的玉山雲海出發，跟著「編輯精選」左右翻頁，進入山岳圖鑑用 `List` 與搜尋找山，點進詳細頁看相簿、故事、亮點、路線與行前資訊；再到「行前基地」翻三大功課、看山岳影院、打勾打包清單、用 App 內建 WebView 打開官方網站；最後把走過的山收進「完登手札」，集滿十座還有完登成就動畫。

- GitHub：<https://github.com/wcrae122/IslandPeaks>
- Medium 草稿：`docs/medium-draft.md`（含 `docs/medium/` 的 6 張示意圖）
- 線上 Landing page：<https://wcrae122.github.io/IslandPeaks/>（原始碼在 `landing/`；根目錄 `index.html` 會自動導向）
- 下載專案：<https://github.com/wcrae122/IslandPeaks/archive/refs/heads/main.zip>
- 素材授權：`CREDITS.md`

![島峰誌首頁](docs/screenshots/01-explore.png)

## 畫面截圖

以下皆為 **iPhone 18 Pro（iOS 27.3）** 模擬器的實際截圖，共 22 張，放在 `docs/screenshots/`。

### iPhone（tab bar 在下方）

| 探索首頁 | 編輯精選：水平分頁 | 山岳圖鑑：List |
|---|---|---|
| <img src="docs/screenshots/01-explore.png" width="230"> | <img src="docs/screenshots/02-explore-featured.png" width="230"> | <img src="docs/screenshots/03-peaks.png" width="230"> |

| 搜尋「雪山」 | 玉山主峰詳細頁 | 詳細頁：底片色調 |
|---|---|---|
| <img src="docs/screenshots/04-peaks-search.png" width="230"> | <img src="docs/screenshots/05-detail-yushan.png" width="230"> | <img src="docs/screenshots/06-detail-film-look.png" width="230"> |

| 路線節點 | 山岳寫真：格子照片牆 | 山岳寫真：中央山脈篩選 |
|---|---|---|
| <img src="docs/screenshots/07-detail-route.png" width="230"> | <img src="docs/screenshots/08-gallery.png" width="230"> | <img src="docs/screenshots/09-gallery-central.png" width="230"> |

| 行前基地 | 山岳影院：VideoPlayer | 打包清單 |
|---|---|---|
| <img src="docs/screenshots/10-basecamp.png" width="230"> | <img src="docs/screenshots/11-basecamp-film.png" width="230"> | <img src="docs/screenshots/12-basecamp-packing.png" width="230"> |

| 延伸站點 | App 內 WebView | 完登手札（3 座） |
|---|---|---|
| <img src="docs/screenshots/13-basecamp-web.png" width="230"> | <img src="docs/screenshots/14-webview.png" width="230"> | <img src="docs/screenshots/15-journal.png" width="230"> |

| 完登 10 座：成就動畫 | 山友鏡頭：AsyncImage | 深色模式：首頁 |
|---|---|---|
| <img src="docs/screenshots/16-journal-all.png" width="230"> | <img src="docs/screenshots/17-community.png" width="230"> | <img src="docs/screenshots/18-dark-explore.png" width="230"> |

| 深色模式：雪山主峰 | 深色模式：山岳影院 | 深色模式：完登手札 |
|---|---|---|
| <img src="docs/screenshots/19-dark-detail.png" width="230"> | <img src="docs/screenshots/20-dark-film.png" width="230"> | <img src="docs/screenshots/21-dark-journal.png" width="230"> |

| 翻書模式：整頁滿版山景 | | |
|---|---|---|
| <img src="docs/screenshots/22-book-reader.png" width="230"> | | |

> iPad 版同樣支援上方 tab bar 與側邊欄（`TabView` + `Tab` + `.tabViewStyle(.sidebarAdaptable)`）；依需求不附 iPad 截圖。

## 題目要求對照

### 基本功能

| 題目要求 | 島峰誌的實作 |
|---|---|
| 開發多頁面 App，新增檔案定義頁面 | 5 個 tab 根頁面、山岳詳細頁、維基百科 WebView 頁，以及可重用的元件檔；全部放在 `IslandPeaks/` 下的 `Models`／`Logic`／`State`／`Services`／`Support`／`Views`。 |
| `NavigationStack` + `NavigationLink` 切換頁面、傳資料到下一頁，navigation bar 顯示標題 | 每個 tab 都有自己的 `NavigationStack`。列表、照片牆、精選卡、徽章與下一座推薦都用 `NavigationLink(value: mountain)` 傳入 `Mountain`，由 `.navigationDestination(for: Mountain.self)` 開啟 `MountainDetailView`；所有頁面以 `.navigationTitle(...)` 顯示標題。 |
| 資料存在 array，成員是遵從 `Identifiable` 的自訂 struct | `MountainCatalog.all` 是 `[Mountain]`；`Mountain: Identifiable, Hashable`。另外 `MountainPhoto`、`MountainHighlight`、`RouteStop`、`GuideTopic`、`GuideStep`、`PackingItem`、`WebResource`、`CommunityPost` 也都是 `Identifiable` 的 struct。 |
| `List` 搭配 `Identifiable` 資料 | `PeaksView` 用 `List` 顯示 10 座山，依 5 條山脈分 Section；每一列是 `ForEach(items)` 的 `MountainRow`，列本身也是 `NavigationLink`。 |
| `TabView` + `Tab`，iPhone tab bar 在下方、iPad 在上方且能顯示側邊欄 | `RootTabView` 使用 iOS 18 的 `TabView` + `Tab("探索", systemImage:..., value:...)` 與 `.tabViewStyle(.sidebarAdaptable)`。iPhone 顯示下方 tab bar；iPad 顯示上方 tab bar 與側邊欄切換按鈕。 |
| 水平滑動分頁：`TabView` + `page` | 山岳詳細頁的相簿使用 `TabView` + `.tabViewStyle(.page(indexDisplayMode: .never))`，搭配自訂分頁圓點；行前基地的「行前三大功課」也是同一種寫法。 |
| 水平滑動分頁：`ScrollView` + `scrollTargetBehavior(.paging)` | 探索首頁的「編輯精選」使用 `ScrollView(.horizontal)` + `LazyHStack` + `.scrollTargetLayout()` + `.scrollTargetBehavior(.paging)` + `.containerRelativeFrame(.horizontal)`，並加上 `.scrollTransition`。 |
| 使用 SwiftUI animation | 首頁主視覺 9 秒 Ken Burns 縮放、卡片進場彈簧動畫、`scrollTransition` 縮放淡出、進度環 `trim` 動畫、數字 `.contentTransition(.numericText())`、`withAnimation` 切換篩選與收藏。 |
| 利用 `transition` 設定元件出現動畫 | 按下「標記為完登」時 `SummitBurst` 粒子以 `.id(trigger)` 重建並用 `.transition(.opacity)` 出現；完登成就橫幅用 `.transition(.scale(scale: 0.86).combined(with: .opacity))`；徽章打勾用 `.transition(.scale.combined(with: .opacity))`。 |
| SF Symbol 動畫（`symbolEffect`） | 太陽、山岳亮點、新手提示等用 `.symbolEffect(.pulse, options: .repeating)`；完登按鈕、打勾、徽章、等級用 `.symbolEffect(.bounce, value:)`；打勾圈與風格圖示用 `.contentTransition(.symbolEffect(.replace))`。 |
| 顯示網頁：WebView | `WebGuideView` 在 iOS 26 以上直接使用 SwiftUI 原生 `WebView(url:)`；因部署目標是 iOS 18，較舊系統自動退回 `WKWebView` 的 `UIViewRepresentable` 包裝。行前基地可開啟登山申請一站式服務網、玉山國家公園、林業及自然保育署；每座山的詳細頁可開啟維基百科。 |
| 支援 dark mode & light mode | `Palette` 以 `UIColor { traits in ... }` 動態配色，App 不強制 `preferredColorScheme`；截圖 18–21 為深色模式，其餘為淺色模式。啟動畫面用固定的深綠色票，不影響 App 內外觀。 |
| 使用 SF Symbol | 全 App 的 icon 都是 SF Symbols（`mountain.2.fill`、`sun.horizon.fill`、`backpack.fill`、`checkmark.seal.fill`、`figure.hiking` 等）。 |
| 實現格子狀排列的照片牆 | `GalleryView` 以 `LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))])` 排列 10 張照片；iPhone 兩欄、iPad 多欄，可依山脈篩選，點擊進入詳細頁。 |
| 上下捲動頁面裡有水平捲動區塊 | 探索首頁是垂直 `ScrollView`，裡面有「編輯精選」水平分頁與「山友鏡頭」水平 `ScrollView`；行前基地也是垂直 `ScrollView` 裡放水平分頁 `TabView`。 |
| 使用 `VideoPlayer` 播放影片 | `MountainFilmView` 以 `VideoPlayer(player:)` 播放 `mountain_film.mp4`；`AVQueuePlayer` + `AVPlayerLooper` 讓 8.3 秒的無聲山岳影片自動循環，平時暫停、點播放鍵即可播放。 |
| 設定 App Icon & 名稱 | `AppIcon.appiconset` 為 1024×1024 圖示；`Info.plist` 的 `CFBundleDisplayName` 設為「島峰誌」。 |
| 使用 Information property list 設定開頭畫面 | `IslandPeaks/Info.plist` 設定 `UILaunchScreen`：`UIColorName = LaunchBackground`、`UIImageName = LaunchMark`、`UIImageRespectsSafeAreaInsets = true`，不使用舊式 LaunchScreen.storyboard。 |

### 加分功能

| 加分項 | 實作 |
|---|---|
| 精美的 landing page | `landing/index.html` + `styles.css` + `script.js`：深色山岳風格的產品首頁，含 hero、特色卡、iPhone 截圖展示、技術清單、素材來源與滾動進場動畫；已部署在 <https://wcrae122.github.io/IslandPeaks/>。 |
| 整頁式翻書模式（像翻書一樣的 page curl） | 詳細頁相簿左上角的「翻書模式」按鈕以 `fullScreenCover` 開啟 `BookReaderView`；`PageCurlReader` 包裝 `UIPageViewController(transitionStyle: .pageCurl)`，整頁滿版山景、左右滑動時書頁真的捲起來，下方圓點可跳頁，原色／底片／霧林色調會一起帶進全螢幕（截圖 22）。 |
| 固定 section header（pinned header） | `PeaksView` 的 `List` Section header 在滑動時固定於列表頂端，讓 5 條山脈的分組標題一直可見；`LazyHStack` 用在首頁「編輯精選」的水平分頁。原本想用 `LazyVStack(pinnedViews:)` 包住 `LazyVGrid`，但實測在 iOS 27 會讓照片牆在捲動後空白，因此改用穩定的 `List` pinned header 呈現同樣效果。 |
| 生動有趣的圖片效果 modifier | `PhotoLookModifier` 以 `saturation`、`contrast`、`brightness`、`colorMultiply`、`hueRotation`、`blur`、`blendMode` 做出「原色／底片／霧林」三種色調，在詳細頁相簿下方用 segmented `Picker` 即時切換（截圖 06）。 |
| 簡化大量 modifier 的 `ViewModifier` | `CardBackground` 統一卡片圓角、背景、邊線與陰影，透過 `.cardStyle(...)` 使用；`PhotoLookModifier` 也是自訂 `ViewModifier`。 |
| 顯示網路圖片：`AsyncImage` | 首頁「山友鏡頭」以 `AsyncImage` 載入 GitHub Raw 上的 `docs/remote/*.jpg`（成功、失敗、載入中三種 phase 都有處理；失敗時退回 App 內同名照片）。 |
| 動畫效果 | 見上方 animation、transition、symbolEffect 與自製粒子爆發 `SummitBurst`。 |
| 免費素材 | 31 張照片來自 Wikimedia Commons（CC BY 3.0／CC BY-SA 3.0／CC BY-SA 4.0／CC0）；音效為 Kenney Interface Sounds（CC0）；影片由免費照片剪輯；圖示使用 Material Design Icons（Apache 2.0）。詳見 `CREDITS.md`。 |

## 五個 tab 與功能

1. **探索**：玉山雲海主視覺（Ken Burns 縮放）、完登進度環、`scrollTargetBehavior(.paging)` 的編輯精選、`AsyncImage` 山友鏡頭。
2. **山岳**：`List` 圖鑑、5 條山脈 pinned section header、`searchable` 搜尋、山脈篩選、空狀態。
3. **寫真**：`LazyVGrid` 照片牆、山脈篩選列、`scrollTransition`、導向詳細頁。
4. **行前**：「行前三大功課」水平分頁、`VideoPlayer` 山岳影院、可互動打包清單、官方網站 WebView。
5. **完登**：進度環、等級（見習山友 → 山林旅人 → 稜線行者 → 島峰收藏家 → 完登傳說）、下一座推薦、徽章牆、十座完登成就動畫。

### 收錄的 10 座山岳

| 山岳 | 海拔 | 山脈 | 行程 | 特色 |
|---|---:|---|---|---|
| 玉山主峰 | 3,952 m | 玉山山脈 | 2 天 | 台灣第一高峰 |
| 雪山主峰 | 3,886 m | 雪山山脈 | 2 天 | 台灣第二高峰、雪山圈谷 |
| 南湖大山 | 3,742 m | 中央山脈 | 4 天 | 帝王之山、五岩峰 |
| 奇萊主山 | 3,560 m | 中央山脈 | 3 天 | 黑色奇萊 |
| 大霸尖山 | 3,492 m | 雪山山脈 | 3 天 | 世紀奇峰 |
| 合歡主峰 | 3,417 m | 中央山脈 | 1 天 | 最親民的百岳 |
| 石門山 | 3,237 m | 中央山脈 | 1 天 | 最短百岳 |
| 北大武山 | 3,092 m | 中央山脈 | 2 天 | 南台灣屏障、雲海 |
| 大塔山 | 2,663 m | 阿里山山脈 | 1 天 | 阿里山山脈最高峰 |
| 新港山（新港大山） | 1,682 m | 海岸山脈 | 1 天 | 海岸山脈最高峰 |

每座山都有：3 張相簿照片（含攝影者與授權）、一句標語、一段摘要、兩段故事、4 個亮點、路線節點時間軸、最佳季節／水源／入山入園／所在地，以及維基百科連結。

> 山岳資料依公開地理資訊整理，作為電子書內容與互動示範；實際入山前請以國家公園、林業及自然保育署、警政署與中央氣象署的最新公告為準。

## 動畫與互動細節

- **首頁主視覺**：`heroScale` 以 `.easeInOut(duration: 9).repeatForever(autoreverses: true)` 在 1.0 與 1.1 之間緩慢縮放，照片以 `GeometryReader` 裁切不撐開版面。
- **進場動畫**：首頁三個區塊與照片牆的 10 張照片以 `.spring(response: 0.6, dampingFraction: 0.84)` 加 `delay` 交錯進場；照片牆進出畫面時再用 `.scrollTransition(.animated)` 縮放與淡出。
- **水平分頁**：
  - 詳細頁相簿：`TabView(selection:)` + `.tabViewStyle(.page(indexDisplayMode: .never))` + `.tag(index)`，自訂圓點按鈕以 `withAnimation(.spring(...))` 切換。
  - 首頁編輯精選：`LazyHStack` 內每張卡用 `.containerRelativeFrame(.horizontal)` 佔滿一頁，`scrollTargetLayout()` 讓 `.scrollTargetBehavior(.paging)` 知道分頁邊界。
- **翻書模式**：`MountainDetailView` 的相簿左上角有「翻書模式」按鈕，以 `.fullScreenCover` 呈現 `BookReaderView`。`PageCurlReader` 是 `UIViewControllerRepresentable`，裡面包的是 `UIPageViewController(transitionStyle: .pageCurl, navigationOrientation: .horizontal)`；每一頁是 `UIHostingController<BookPageView>`，照片以 `scaledToFill` 滿版鋪滿、上下加上漸層與文字，滑動時由 UIKit 負責真正的書頁捲曲，翻完一頁由 delegate 播放 `.pick` 音效。
- **完登粒子**：`SummitBurst` 有 16 顆金色、橘色、綠色與白色粒子（sparkle／leaf／circle），由按鈕中心以 `cos`／`sin` 放射，每顆粒子有 0.012 秒遞增延遲；1.1 秒後以 `withAnimation` 淡出。
- **SF Symbol**：`symbolEffect(.bounce, value:)` 用於完登、等級、打包打勾與徽章；`symbolEffect(.pulse, options: .repeating)` 用於首頁太陽、亮點圖示、空狀態、成就獎盃；`contentTransition(.symbolEffect(.replace))` 用於 seal／checkmark、circle／checkmark 與照片風格圖示。
- **照片色調**：`PhotoLookModifier` 的 `.film` 用 `saturation(0.82)`、`contrast(1.14)`、`brightness(-0.02)`、`colorMultiply` 與 multiply overlay；`.mist` 用 `saturation(0.58)`、`contrast(0.9)`、`blur(radius: 1.4)`、`hueRotation(-10°)` 與 screen overlay。
- **觸覺與音效**：完登使用 `.sensoryFeedback(.success, trigger:)`、打包全部完成使用 `.sensoryFeedback(.success, trigger:)`；`SoundPlayer` 以 `.ambient` 類別播放 4 個 CC0 音效，遵守靜音鍵。
- **持久化**：`MountainStore` 以 `UserDefaults` 儲存完登清單與打包清單；寫入前會過濾不存在的 ID，壞資料自動回退為空清單。

## 開啟與執行

需求：**Xcode 16 以上、iOS 18 以上**（截圖以 Xcode 27.3／iOS 27.3 模擬器拍攝），Swift 5 語言模式，**沒有任何第三方套件**。

```bash
open IslandPeaks.xcodeproj
```

選 `IslandPeaks` scheme 與任一 iPhone／iPad 模擬器後執行（⌘R）。專案已設定自動簽章與 `GENERATE_INFOPLIST_FILE = NO`，`Info.plist` 直接放在 `IslandPeaks/Info.plist`，模擬器不需填 Team 就能跑。

> iOS 26 以上才會走到 SwiftUI 原生 `WebView(url:)`；iOS 18–25 會走 `WKWebView` 的 `LegacyWebView`，功能相同。

### 重新產生 Xcode 專案

`IslandPeaks.xcodeproj/project.pbxproj` 由 `Tools/gen_xcodeproj.py` 產生；新增或搬移 Swift 檔後可重新執行：

```bash
python3 Tools/gen_xcodeproj.py
```

若安裝了 [XcodeGen](https://github.com/yonaskolb/XcodeGen)，也可以改用 `project.yml`：

```bash
xcodegen generate --spec project.yml
```

### 重新產生照片、圖示與影片

```bash
python3 Tools/prepare_assets.py
```

腳本會：向 Wikimedia Commons API 取得 31 張照片的中繼資料、下載 1600 px 縮圖、置中裁切成 3:2 並寫入 Asset Catalog；用 Pillow 合成 App 圖示與 LaunchMark；用 Pillow + imageio-ffmpeg 產生 `mountain_film.mp4`；從隔壁的 `../AquaLab/AquaLab/Resources` 複製 Kenney CC0 音效（若不存在則略過）。需要 Pillow、numpy、imageio-ffmpeg 與 macOS 的 `qlmanage`。已產生的素材都 commit 在專案裡，不執行腳本也能直接編譯。

### 重新拍攝截圖

```bash
Tools/screenshots.sh "iPhone 18 Pro"
```

腳本會建置 App、清除舊資料、安裝到模擬器、用展示模式參數啟動 App，並以啟動畫面的深綠色像素判斷「第一幀是否已渲染」，避免拍到啟動畫面或轉場；機型名稱可換成你機器上 `xcrun simctl list devices available` 看到的可用 iPhone 名稱。

## 測試

```bash
xcodebuild test -project IslandPeaks.xcodeproj -scheme IslandPeaks \
  -destination 'platform=iOS Simulator,name=iPhone 18 Pro'
```

`IslandPeaksTests/` 有 **4 個測試檔、35 個測試**，在 iPhone 18 Pro 模擬器（iOS 27.3）全數通過：

- `MountainCatalogTests`（11）：10 座山與 5 條山脈、ID／名稱不重複、海拔由高到低、每座山內容完整、每座山 3 張照片與 credits、30 個 asset 不重複、路線節點合法且包含山頂、highlights 與維基網址、精選順序、格式化（3,952 m／★☆／天數與里程）、Hashable。
- `HikePlannerTests`（9）：進度 0→1 與未知 ID 忽略、累積海拔（10 座合計 32,723 m）、5 個等級門檻、剩餘山岳排序、下一座推薦順序（石門山 → 合歡主峰 → 大塔山 → 新港山 → 玉山 → 雪山 → 北大武山 → 奇萊 → 大霸 → 南湖）、關鍵字搜尋、山脈＋關鍵字篩選、全部完登判斷。
- `MountainStoreTests`（9）：空清單、切換完登、跨實例持久化、十座完登解鎖傳說等級、過濾不存在的 ID、壞資料回退、打包清單切換與持久化、一鍵打包／取消、完登與打包互不干擾。
- `GuideContentTests`（6）：3 個行前功課各有 3 步驟、ID 不重複、8 項打包清單（7 項必備）、3 個 HTTPS 官方站點、3 則山友鏡頭遠端圖片 URL、AppTab 與 PhotoLook 的展示設定。

## 專案架構

```text
IslandPeaks/
├─ IslandPeaks.xcodeproj/            Xcode 專案（由 Tools/gen_xcodeproj.py 產生，含共用 scheme）
├─ project.yml                       XcodeGen 規格（備用）
├─ Info.plist                        在 IslandPeaks/Info.plist：顯示名稱、UILaunchScreen、方向設定
├─ Tools/
│  ├─ gen_xcodeproj.py               產生 project.pbxproj / scheme / workspace
│  ├─ prepare_assets.py              下載免費照片、合成圖示與影片、複製 CC0 音效
│  ├─ photo_meta.json                31 張照片的作者、授權與原始網址
│  └─ screenshots.sh                 建置 + 展示模式拍 22 張 iPhone 截圖
├─ docs/
│  ├─ screenshots/                   22 張 iPhone 截圖
│  ├─ remote/                        AsyncImage 用的 3 張 GitHub Raw 圖片
│  ├─ medium/                        Medium 草稿用的 6 張拼接圖
│  └─ medium-draft.md                Medium 文章草稿（可直接貼上 Medium）
├─ landing/                          精美的 Landing page（純 HTML / CSS / JS）
├─ CREDITS.md                        素材來源與授權明細
├─ IslandPeaks/
│  ├─ IslandPeaksApp.swift           App 入口、注入 MountainStore
│  ├─ Models/
│  │  ├─ Mountain.swift              MountainRange / MountainPhoto / RouteStop / Mountain / MountainCatalog（10 座山資料）
│  │  └─ GuideContent.swift          GuideTopic / PackingItem / WebResource / CommunityPost / GuideCatalog
│  ├─ Logic/
│  │  └─ HikePlanner.swift           SummitRank、進度、累積海拔、等級、下一座推薦、搜尋與篩選
│  ├─ State/
│  │  └─ MountainStore.swift         @Observable 的完登與打包持久化
│  ├─ Services/
│  │  └─ SoundPlayer.swift           CC0 音效播放（AVAudioPlayer）
│  ├─ Support/
│  │  ├─ Theme.swift                 Palette、CardBackground、PhotoLook、PhotoLookModifier、ElevationFormat
│  │  └─ DemoLaunch.swift            AppTab 與截圖用啟動參數解析
│  ├─ Views/
│  │  ├─ RootTabView.swift           TabView + Tab + .sidebarAdaptable
│  │  ├─ ExploreView.swift           首頁：主視覺、進度、編輯精選、山友鏡頭
│  │  ├─ PeaksView.swift             List 圖鑑、pinned headers、搜尋
│  │  ├─ MountainDetailView.swift    相簿分頁、色調 Picker、完登、故事、亮點、路線、行前情報、維基連結、credits
│  │  ├─ GalleryView.swift           LazyVGrid 照片牆、山脈篩選、scrollTransition
│  │  ├─ BasecampView.swift          行前功課分頁、VideoPlayer、打包清單、延伸站點
│  │  ├─ JournalView.swift           完登進度、等級、下一座推薦、徽章牆、成就動畫
│  │  ├─ BookReaderView.swift        全螢幕翻書模式：UIPageViewController(.pageCurl) + 滿版照片頁
│  │  ├─ WebGuideView.swift          iOS 26 WebView + iOS 18 WKWebView fallback
│  │  └─ Components.swift            SectionHeader、RangeChipBar、MountainRow、StatTile、ProgressRing、PhotoTile、CommunityCard、SummitBurst
│  └─ Resources/
│     ├─ Assets.xcassets/            AppIcon、AccentColor、LaunchBackground、LaunchMark、31 個照片 imageset
│     ├─ mountain_film.mp4           8.3 秒 720p 無聲山岳影片
│     └─ tap.wav / pick.wav / pop.wav / success.wav
└─ IslandPeaksTests/                 4 個測試檔、35 個測試
```

## 展示模式啟動參數

`DemoLaunch` 讓截圖腳本不需模擬點擊，直接開啟指定狀態；平常啟動不帶參數，不影響使用者操作。

| 參數 | 說明 |
|---|---|
| `-demoTab explore\|peaks\|gallery\|basecamp\|journal` | 一開始選中的 tab |
| `-demoMountain yushan` | 在「山岳」tab 直接推入該山詳細頁（需搭配 `-demoTab peaks`） |
| `-demoPhoto 1` | 詳細頁相簿初始頁碼（0 起算） |
| `-demoLook natural\|film\|mist` | 詳細頁照片色調 |
| `-demoScroll featured\|community\|route\|story\|film\|packing\|web` | 進場後捲動到指定區塊 |
| `-demoSearch 雪山` | 山岳圖鑑初始搜尋字串 |
| `-demoRange central` | 照片牆／山岳圖鑑初始山脈篩選 |
| `-demoTopic 2` | 行前三大功課初始頁 |
| `-demoPlayFilm` | 山岳影院進場後自動播放 |
| `-demoWeb` | 直接以 App 內 WebView 開啟玉山維基百科頁 |
| `-demoBook` | 在詳細頁直接以全螢幕翻書模式開啟目前照片（可搭配 `-demoPhoto`、`-demoLook`） |
| `-demoSeedSummits yushan,xueshan,nanhu` 或 `all` | 以指定山岳預先填入完登手札（只在完登清單為空時生效，不會寫入永久資料） |

## 素材與授權

- **照片**：31 張全部來自 Wikimedia Commons，授權為 CC BY 3.0、CC BY-SA 3.0、CC BY-SA 4.0 或 CC0；每張照片在 App 內都標註攝影者與授權，完整原始連結、作者與衍生作品說明見 [`CREDITS.md`](CREDITS.md)。
- **音效**：Kenney Interface Sounds（CC0 1.0），4 個 WAV。
- **影片**：由 5 張 CC BY-SA／CC BY 照片以 Pillow + imageio-ffmpeg 剪輯，無聲、無旁白。
- **圖示**：App 內使用 SF Symbols；App 圖示與啟動畫面的山岳圖形為 Material Design Icons `mdi:image-filter-hdr`（Apache 2.0）。
- **App 圖示**：由 `yushan-1`（黃庭富，CC BY-SA 4.0）裁切合成，屬該照片的衍生作品。

## 備註

- 行前基地的「臺灣登山申請一站式服務網」在拍攝當日顯示「系統維護中」，因此 `-demoWeb` 展示改用同一個 `WebGuideView` 載入玉山維基百科頁；App 內仍保留三個官方站點連結。
- 照片為求版面一致，全部以 3:2 置中裁切；原始比例請見 Wikimedia Commons 原圖。
- Medium 草稿已完成在 `docs/medium-draft.md`，需由使用者登入 Medium 後貼上發布（本專案沒有 Medium 帳號權限，不會自動發文）。
