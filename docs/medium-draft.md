# #88 島峰誌：把台灣的山，收進一本會動的 SwiftUI 電子書

> 十座山岳、五條山脈、三十張免費授權照片。從玉山雲海出發，翻到行前基地，再把走過的山收進完登手札。

標籤：SwiftUI、iOS、App Development、Programming、Taiwan

專案：<https://github.com/wcrae122/IslandPeaks>  
Landing page：<https://wcrae122.github.io/IslandPeaks/>

---

每次看到「電子書 App」的作業，第一個問題通常不是怎麼寫，而是**要做什麼主題**。唐詩、電影、美食、寵物……可以選的很多，但我最後選了一個自己真的會想一直打開的主題：**台灣的山**。

這就是 **島峰誌 Island Peaks**：一本收錄 10 座山岳、5 條山脈的互動電子書。它用 SwiftUI 寫成，從 `NavigationStack`、`List`、`TabView` 到 `symbolEffect`、`WebView`、`VideoPlayer` 與 `LazyVGrid` 都在同一個故事裡；沒有第三方套件，也沒有付費圖庫，所有照片都來自 Wikimedia Commons 的免費授權，音效是 Kenney 的 CC0 素材。

![島峰誌的三個核心畫面：探索首頁、山岳圖鑑、玉山主峰詳細頁。](medium/fig1.jpg)

*左起：探索首頁、山岳圖鑑、玉山主峰詳細頁。*

## 從一張玉山雲海開始

首頁不打算做成傳統的目錄頁。整本書從一座山開始：玉山國家公園的雲海與日出，照片以 9 秒的 `repeatForever` 緩慢推近（Ken Burns 效果），下面才是「島峰誌」、標語與兩顆按鈕。

往下滑，第一眼看到的是自己的**完登手札**：一個進度環、目前等級，以及「已完登 3 / 10 座」。接著是**編輯精選**，四張山岳卡排成水平分頁；每一張卡用 `.containerRelativeFrame(.horizontal)` 佔滿一頁，`.scrollTargetLayout()` 告訴 `scrollTargetBehavior(.paging)` 分頁邊界在哪裡，滑到下一張時 `.scrollTransition` 讓卡片縮放、淡出再進來。

再往下是「山友鏡頭」：三張以 `AsyncImage` 從 GitHub Raw 載入的照片，成功、載入中、失敗三種 phase 都各自處理，網路失敗時退回 App 內建的同一張照片。整個首頁是一個垂直 `ScrollView`，裡面放了兩個水平滑動區塊，這也是我認為最像「可以翻的書」的地方。

![首頁的編輯精選、山友鏡頭與照片牆。](medium/fig2.jpg)

*首頁編輯精選以 `ScrollView` + `.scrollTargetBehavior(.paging)` 分頁；山友鏡頭用 `AsyncImage`；照片牆用 `LazyVGrid`。*

## 五個 tab，與 iPad 上搬家到頂端的 tab bar

島峰誌分成五個分頁：**探索、山岳、寫真、行前、完登**。在 iPhone 上，它們是下方一排熟悉的 tab bar；到了 iPad，`TabView` 加上 iOS 18 的 `Tab` API 與 `.tabViewStyle(.sidebarAdaptable)` 之後，tab bar 自動搬到上方，變成細細的一條，左上角還多了一顆側邊欄按鈕。同一份程式碼，不必為 iPad 再寫一個版本。

「山岳」分頁用 `List` 呈現 10 座山，依 5 條山脈分成 Section：中央山脈、雪山山脈、玉山山脈、阿里山山脈、海岸山脈。Section header 會固定在列表頂端，往下滑時仍看得見目前所在的山脈；`.searchable` 搜尋同時比對山名、英文名、山脈、地點、稱號與標語。每一列用 `NavigationLink(value: mountain)` 把 `Mountain` 傳到下一頁，由 `.navigationDestination(for: Mountain.self)` 開啟詳細頁。

![山岳圖鑑的 List、雪山搜尋結果與完登手札。](medium/fig3.jpg)

*左：以 `List` 與山脈 Section 呈現的 10 座山；中：`.searchable` 搜尋「雪山」；右：完登手札。*

## 把「翻頁」做成真的可以翻

很多人以為 SwiftUI 的分頁只有 `TabView` + `.tabViewStyle(.page)` 一種寫法，其實 `ScrollView` + `.scrollTargetBehavior(.paging)` 也能做到，而且兩者在島峰誌裡各司其職：

- **詳細頁相簿**：用 `TabView(selection:)` + `.page(indexDisplayMode: .never)`，三張照片用 `.tag(index)` 對應頁碼，下面再放自訂的膠囊圓點。點圓點時用 `withAnimation(.spring(...))` 切換，滑動時則有系統原生的分頁慣性。
- **首頁編輯精選**：用 `ScrollView(.horizontal)` + `LazyHStack` + `.scrollTargetBehavior(.paging)`，卡片寬度由 `containerRelativeFrame` 決定，搭配 `.scrollTransition` 做進出場的縮放與透明度。
- **行前三大功課**：再回到 `TabView` + `.page`，三張彩色卡片（入山申請、體能與撤退、無痕山林）可以左右滑，也可以點下面的圓點切換。

如果這樣還不夠像書，詳細頁相簿左上角還有一顆「翻書模式」：點下去會用 `fullScreenCover` 進入全螢幕，整張山景滿版鋪滿畫面，左右滑動時由 `UIPageViewController` 的 `.pageCurl` 把整頁捲起來，像翻實體書一樣；下方圓點可以直接跳頁，山名、圖說、攝影者與頁碼都疊在照片上，原本選好的底片或霧林色調也會一起帶進去。

翻頁只是開始，真正讓人想一直玩下去的是**收藏**。詳細頁有一顆「標記為完登」按鈕，按下去時 `MountainStore` 把山岳 ID 寫進 `UserDefaults`，按鈕變成金色，`SummitBurst` 以 16 顆金、橘、綠、白粒子從中心炸開，`symbolEffect(.bounce, value:)` 讓 seal 圖示彈一下，`.sensoryFeedback(.success, trigger:)` 再給一個細微的觸覺回饋。1.1 秒後粒子以 `withAnimation` 淡出。

切到「完登」分頁，進度環用 `trim` 從 0 畫到目前進度，數字用 `.contentTransition(.numericText())` 滾動；等級從「見習山友」到「完登傳說」共五級。十座全部收藏時，會有一張從中央放大進場的成就橫幅（`.transition(.scale(scale: 0.86).combined(with: .opacity))`），徽章牆也會全部點亮。這些動畫不影響資料正確性——完登狀態、累積海拔、下一座推薦全部由同一個 `HikePlanner` 純函式計算，並有單元測試盯著。

![詳細頁的三種照片色調、路線節點，以及十座完登的成就畫面。](medium/fig4.jpg)

*左：底片色調；中：路線節點時間軸；右：十座完登的成就動畫。*

## 照片不只看，還可以「調色」

詳細頁的相簿下方有一個 segmented `Picker`：**原色、底片、霧林**。它不是裝飾，而是真的用 SwiftUI 的圖片 modifier 做出來的：

- `底片`：`saturation(0.82)`、`contrast(1.14)`、`brightness(-0.02)`、`colorMultiply`，再疊一層 multiply 的暖色。
- `霧林`：`saturation(0.58)`、`contrast(0.9)`、`blur(radius: 1.4)`、`hueRotation(-10°)`，再疊一層 screen 的冷霧色。

這些效果被封裝在 `PhotoLookModifier`（一個自訂 `ViewModifier`）裡；卡片共用的圓角、背景、邊線與陰影則收在 `CardBackground`，用 `.cardStyle(...)` 一行套用。這兩個 modifier 讓 View 程式碼乾淨很多，也讓「原色／底片／霧林」的切換有 `.easeInOut` 動畫。

「寫真」分頁則是純粹的照片牆：`LazyVGrid` 的 `GridItem(.adaptive(minimum: 150))` 讓 iPhone 自動排成兩欄、iPad 排成多欄；上方一排山脈篩選 chip，點「中央山脈」就只剩五座中央山脈的山，搭配 `scrollTransition` 讓照片進出畫面時縮放、淡出。山岳圖鑑的 `List` Section header 則會在滑動時固定在頂端，提醒你現在看到哪一條山脈。

## 行前基地：把「看書」變成「做功課」

山岳電子書如果只有照片和故事，好像少了一點什麼。於是第四個分頁做成**行前基地**：三張可翻頁的行前功課、一段 `VideoPlayer` 影片、一份可以打勾的打包清單，以及三個用 App 內建 WebView 打開的官方網站。

山岳影院播放的 `mountain_film.mp4` 是一段 8.3 秒、720p、無聲的短片：五座山（玉山、雪山、南湖、大霸、北大武）以緩慢推鏡與交叉淡化串起來，開頭是「島峰誌」，每一段換場時在左下角標出山名與海拔。播放器用 `AVQueuePlayer` + `AVPlayerLooper` 自動循環，`VideoPlayer(player:)` 本身提供播放控制；平時停在第一幀，按下播放才開始。

打包清單有 8 個項目，7 個標成「必備」：背包、飲水、行動糧、保暖中層與風雨衣、頭燈、離線地圖、急救包，以及選配的登山杖。點項目可以打勾，`circle` 與 `checkmark.circle.fill` 之間用 `.contentTransition(.symbolEffect(.replace))` 切換，還有一個「一鍵打包」會把全部項目一次勾滿；狀態同樣存在 `UserDefaults`，下次打開還在。

WebView 則是一個有趣的相容性練習。從 iOS 26 開始，SwiftUI 可以直接寫 `WebView(url: url)`；但專案的部署目標是 iOS 18，所以我用 `if #available(iOS 26.0, *)` 走原生 `WebView`，其他版本退回 `WKWebView` 的 `UIViewRepresentable` 包裝。詳細頁的「在 App 內開啟維基百科」與行前基地的三個官方站點都共用同一個 `WebGuideView`，右上角再放一顆 Safari 按鈕，想跳出 App 看也可以。

![行前基地：山岳影院、打包清單與 App 內 WebView。](medium/fig5.jpg)

*左：山岳影院；中：打包清單；右：以 App 內 WebView 開啟維基百科。*

## 免費素材，也可以做得很有質感

這次最大的體會是：**素材來源選得好，App 的完成度就先贏一半**。

- **照片**：31 張全部來自 Wikimedia Commons，授權是 CC BY 3.0、CC BY-SA 3.0、CC BY-SA 4.0 或 CC0。每一張都在 App 內標註攝影者與授權，GitHub 的 `CREDITS.md` 有原始檔連結、作者與授權網址。為了版面一致，全部以 3:2 置中裁切，但原始比例都保留在 Wikimedia Commons。
- **音效**：Kenney Interface Sounds（CC0 1.0），選了四個：選取、切換、完成、成功。`SoundPlayer` 用 `.ambient` 類別，所以會尊重裝置靜音鍵。
- **App 圖示**：把 `yushan-1` 的照片裁成方形、壓上深綠色遮色片，再疊上 Material Design Icons 的山岳圖形（Apache 2.0）；啟動畫面的山岳 mark 也是同一個圖示。App 圖示屬於那張 CC BY-SA 照片的衍生作品，這點也寫在 `CREDITS.md`。
- **影片**：沒有另外下載影片檔，而是用 `Tools/prepare_assets.py` 把五張免費照片以 Pillow 與 imageio-ffmpeg 加上推鏡、淡化與字卡，剪成 8.3 秒的無聲影片。

App 的圖片全部放在 Asset Catalog，所以沒有網路也能看到所有山岳照片；只有首頁「山友鏡頭」的 `AsyncImage` 會嘗試從 GitHub Raw 載入，失敗時自動退回 App 內的照片。

![深色模式：首頁、雪山主峰、山岳影院與完登手札。](medium/fig6.jpg)

*深色模式不是另外做一份，而是同一套 `Palette` 動態顏色跟著系統切換。*

## 介面只留下標題、資料與狀態

做這種作業型 App，很容易不小心把畫面變成「功能說明書」：每個標題下面再補一行灰色小字，告訴使用者這裡可以滑、那裡可以點。這次我刻意把那些補充敘述全部拿掉——**標題就是標題，資料就是資料，狀態就是狀態**。

相簿下面的圓點與「1 / 3」告訴你可以滑；進度環與「3 / 10 座」告訴你還差幾座；「還差 4 項」與勾勾告訴你背包收好了沒；完登按鈕按下去變成金色，粒子炸開，就這樣。使用者不需要被解釋「這裡在幹嘛」，他們從畫面的回饋就會知道。

## 把作業變成作品：35 個測試與可重現的素材腳本

島峰誌的邏輯全部抽在 `Logic/` 與 `State/`，不 import SwiftUI：

- `MountainCatalog`：10 座山、5 條山脈、30 張相簿照片，每座山都有故事、4 個亮點、路線節點、行前資訊與維基連結。
- `HikePlanner`：完登進度、累積海拔（十座合計 32,723 m）、五級等級、下一座推薦的排序（難度 → 里程 → 海拔）、關鍵字與山脈篩選。
- `MountainStore`：`@Observable` 的完登與打包清單，寫入 `UserDefaults`，載入時過濾不存在的 ID，壞資料回退成空清單。

四個測試檔、35 個測試，在 iPhone 18 Pro 模擬器（iOS 27.3）全部通過：

- `MountainCatalogTests`（11）
- `HikePlannerTests`（9）
- `MountainStoreTests`（9）
- `GuideContentTests`（6）

素材也做成可重現的：`Tools/prepare_assets.py` 會抓 Wikimedia Commons 的中繼資料、下載照片、裁切、寫入 Asset Catalog、合成圖示與影片；`Tools/screenshots.sh` 會建置、安裝、用展示模式參數啟動 App，拍下 21 張 iPhone 截圖；腳本甚至會用像素判斷啟動畫面是否已經消失，避免拍到那張深綠色的 launch screen。

## 小結

島峰誌最後有 5 個分頁、10 座山岳、31 張免費授權照片、1 段影片、4 個音效、3 個官方網站連結，以及 35 個測試。但對我來說，最大的收穫是找到一個**會讓自己想把它做得更好**的主題：當你真心在意玉山的那張雲海、在意石門山是不是被排在「下一座推薦」的第一位，那些原本只是作業要求的 `NavigationStack`、`List`、`TabView`、`symbolEffect`，就突然都變成理所當然的選擇。

專案放在 [github.com/wcrae122/IslandPeaks](https://github.com/wcrae122/IslandPeaks)：Xcode 16+、iOS 18+、沒有任何第三方套件。Landing page 在 [wcrae122.github.io/IslandPeaks](https://wcrae122.github.io/IslandPeaks/)，素材授權在 [CREDITS.md](https://github.com/wcrae122/IslandPeaks/blob/main/CREDITS.md)。

如果你也正在做自己的第一本 SwiftUI 電子書，希望這篇文章能給你一點靈感：先找到一座你真的想介紹的山，其餘的，就從首頁那張照片開始吧。
