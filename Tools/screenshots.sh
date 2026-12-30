#!/bin/bash
# 建置 App，並用展示模式（DemoLaunch 參數）在模擬器上拍下各狀態的截圖。
# 用法：Tools/screenshots.sh [iPhone simulator name]
#   Tools/screenshots.sh "iPhone 18 Pro"
set -euo pipefail

cd "$(dirname "$0")/.."
DEVICE="${1:-iPhone 18 Pro}"
BUNDLE_ID="com.wcrae.IslandPeaks"
DERIVED="build/DerivedData"
APP="$DERIVED/Build/Products/Debug-iphonesimulator/IslandPeaks.app"
OUT="docs/screenshots"
PROBE="$OUT/.probe.png"

xcodebuild build \
  -project IslandPeaks.xcodeproj \
  -scheme IslandPeaks \
  -destination "platform=iOS Simulator,name=$DEVICE" \
  -derivedDataPath "$DERIVED" \
  -quiet

xcrun simctl boot "$DEVICE" 2>/dev/null || true
xcrun simctl bootstatus "$DEVICE" -b >/dev/null 2>&1 || true
xcrun simctl ui "$DEVICE" appearance light >/dev/null 2>&1 || true

# 每次都從乾淨的 App 資料開始（完登紀錄與打包清單歸零）。
xcrun simctl uninstall "$DEVICE" "$BUNDLE_ID" >/dev/null 2>&1 || true
xcrun simctl install "$DEVICE" "$APP"
xcrun simctl status_bar "$DEVICE" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 >/dev/null 2>&1 || true
mkdir -p "$OUT"

# 迴圈 1 = 這張截圖還是啟動畫面（深綠色底；四個取樣點都是實測的 (0, 60, 50) 附近）。
# 注意：Asset Catalog 的 #123B32 經模擬器 Display P3 轉換後，截圖量到的是 (0, 60, 50)，
# 所以這裡用「暗紅、綠色中等、藍色略低」的範圍判斷，而不是精準比對色票。
is_launch_screen() {
  python3 - "$1" <<'PY'
import sys
from PIL import Image
try:
    im = Image.open(sys.argv[1]).convert("RGB")
except Exception:
    sys.exit(1)
w, h = im.size
points = [(int(w * .06), int(h * .28)), (int(w * .06), int(h * .62)), (int(w * .94), int(h * .62)), (int(w * .94), int(h * .28))]
def green(p):
    return p[0] <= 30 and 44 <= p[1] <= 74 and 38 <= p[2] <= 66 and (p[1] - p[0]) >= 24
sys.exit(0 if all(green(im.getpixel(p)) for p in points) else 1)
PY
}

wait_until_rendered() {
  local tries=0
  while [ "$tries" -lt 40 ]; do
    xcrun simctl io "$DEVICE" screenshot "$PROBE" >/dev/null 2>&1 || true
    if ! is_launch_screen "$PROBE"; then return 0; fi
    tries=$((tries + 1))
    sleep 1
  done
  echo "  ! $DEVICE 等了 40 秒還停在啟動畫面，仍繼續拍攝" >&2
  return 0
}

# 第一次冷啟動先暖機（模擬器第一次啟動 App 可能超過 20 秒）。
xcrun simctl launch "$DEVICE" "$BUNDLE_ID" >/dev/null
sleep 2
wait_until_rendered
sleep 3
xcrun simctl terminate "$DEVICE" "$BUNDLE_ID" >/dev/null 2>&1 || true

shot() {
  local name="$1"; local extra="$2"; shift 2
  xcrun simctl terminate "$DEVICE" "$BUNDLE_ID" >/dev/null 2>&1 || true
  sleep 0.7
  xcrun simctl launch "$DEVICE" "$BUNDLE_ID" "$@" >/dev/null
  sleep 2
  wait_until_rendered
  sleep "$extra"
  xcrun simctl io "$DEVICE" screenshot "$OUT/$name" >/dev/null 2>&1
  local sanity=0
  while is_launch_screen "$OUT/$name" && [ "$sanity" -lt 4 ]; do
    sanity=$((sanity + 1))
    sleep 4
    xcrun simctl io "$DEVICE" screenshot "$OUT/$name" >/dev/null 2>&1
  done
  echo "captured $OUT/$name"
}

shot "01-explore.png" 2.2
shot "02-explore-featured.png" 2.2 -demoScroll featured
shot "03-peaks.png" 2.2 -demoTab peaks
shot "04-peaks-search.png" 2.2 -demoTab peaks -demoSearch "雪山"
shot "05-detail-yushan.png" 2.2 -demoTab peaks -demoMountain yushan
shot "06-detail-film-look.png" 2.2 -demoTab peaks -demoMountain yushan -demoPhoto 1 -demoLook film
shot "07-detail-route.png" 3.2 -demoTab peaks -demoMountain beidawu -demoScroll route
shot "08-gallery.png" 2.2 -demoTab gallery
shot "09-gallery-central.png" 2.2 -demoTab gallery -demoRange central
shot "10-basecamp.png" 2.2 -demoTab basecamp
shot "11-basecamp-film.png" 2.2 -demoTab basecamp -demoScroll film -demoPlayFilm
shot "12-basecamp-packing.png" 2.2 -demoTab basecamp -demoScroll packing
shot "13-basecamp-web.png" 3.2 -demoTab basecamp -demoScroll web
shot "14-webview.png" 7.0 -demoTab basecamp -demoWeb
shot "15-journal.png" 2.2 -demoTab journal -demoSeedSummits yushan,xueshan,nanhu
shot "16-journal-all.png" 2.6 -demoTab journal -demoSeedSummits all
shot "17-community.png" 4.0 -demoScroll community

xcrun simctl ui "$DEVICE" appearance dark >/dev/null 2>&1 || true
shot "18-dark-explore.png" 2.2
shot "19-dark-detail.png" 2.2 -demoTab peaks -demoMountain xueshan
shot "20-dark-film.png" 2.2 -demoTab basecamp -demoScroll film -demoPlayFilm
shot "21-dark-journal.png" 2.2 -demoTab journal -demoSeedSummits yushan,xueshan,nanhu,beidawu
xcrun simctl ui "$DEVICE" appearance light >/dev/null 2>&1 || true
shot "22-book-reader.png" 3.0 -demoTab peaks -demoMountain yushan -demoPhoto 1 -demoLook film -demoBook

rm -f "$PROBE"
echo "done"
