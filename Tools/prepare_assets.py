#!/usr/bin/env python3
"""Download free photos/sounds and assemble the few composed assets IslandPeaks needs.

* Photos: Wikimedia Commons (CC BY / CC BY-SA / CC0 only), centre-cropped to 3:2.
* App icon + launch mark: a CC0/CC BY photo + Material Design Icon (Apache 2.0),
  composited with Pillow. No hand-drawn illustration.
* Film: a short slideshow of the free photos rendered to H.264 with imageio-ffmpeg.
* UI sounds: Kenney Interface Sounds (CC0), copied from the sibling AquaLab repo.

Usage: python3 Tools/prepare_assets.py
Requires: Pillow, numpy, imageio-ffmpeg, macOS `qlmanage` (only for the icon SVG).
"""
from __future__ import annotations

import json
import re
import shutil
import subprocess
import sys
import urllib.parse
import urllib.request
from io import BytesIO
from pathlib import Path

from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont
import numpy as np

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "IslandPeaks/Resources/Assets.xcassets"
REMOTE = ROOT / "docs/remote"
TMP = Path("/private/var/folders/bh/pk1d9m0x367_nly653k2pq3m0000gn/T/opencode/ip_assets/build")
UA = {"User-Agent": "IslandPeaksApp/1.0 (educational SwiftUI project; wcrae122@users.noreply.github.com)"}
ICON_URL = "https://api.iconify.design/mdi/image-filter-hdr.svg?color=%23000000&width=512"

PHOTO_PLAN: dict[str, tuple[str, str]] = {
    "yushan-1": ("File:9 DSC09575-Yushan.jpg", "玉山主峰南壁，藍天之下更顯巍峨。"),
    "yushan-2": ("File:Yushan(jade mountain) in the morning.jpg", "晨光中的玉山主峰與東側稜線。"),
    "yushan-3": ("File:Yushan Taiwan.jpg", "夕照把玉山主峰染成金橘色。"),
    "yushan-hero": ("File:Yu-Shan National Park(WDPA-9030)-PeterWen-2.jpg", "從玉山國家公園遠望群山與雲海。"),
    "xueshan-1": ("File:HsuehMountain.jpg", "雪山主峰與藍天，山頂可見裸露岩層。"),
    "xueshan-2": ("File:由雪山主峰看雪山圈谷.jpg", "從雪山主峰俯瞰雪山一號圈谷。"),
    "xueshan-3": ("File:雪山主峰南側山坡的玉山圓柏白木林.jpg", "雪山主峰南側的玉山圓柏白木林。"),
    "nanhu-1": ("File:Nanhu Mountain (Yi Sun)03.jpg", "南湖大山雄踞中央山脈，山勢厚實。"),
    "nanhu-2": ("File:NanhuMountain 02.jpg", "南湖大山與周邊稜線，岩峰層層相疊。"),
    "nanhu-3": ("File:Nanhu Cirque.jpg", "南湖圈谷，冰河時期留下的冰斗地形。"),
    "dabajian-1": ("File:DabajianANDXiaobajianMountains.jpg", "大霸尖山與小霸尖山同框，酒桶狀岩峰十分醒目。"),
    "dabajian-2": ("File:DabajianMountain.jpg", "近看大霸尖山，裸露岩壁拔地而起。"),
    "dabajian-3": ("File:DabajianMountain ChunYuanLiu.jpg", "空拍大霸尖山與聖稜線。"),
    "qilai-1": ("File:Chilai Main Peak - Chien Tzu Hao - 01.jpg", "奇萊主山，黑色奇萊的峻峭山勢。"),
    "qilai-2": ("File:MountainChiLai.jpg", "從遠處眺望奇萊主山。"),
    "qilai-3": ("File:紅毛杜鵑遠眺奇萊北峰.jpg", "紅毛杜鵑盛開時遠眺奇萊北峰。"),
    "hehuan-1": ("File:Moumt Hehuan Main Peak weisheng lu.jpg", "合歡主峰的金黃色高山草原。"),
    "hehuan-2": ("File:WDPA ID 9287 Mount Hehuan Main Peak.jpg", "合歡主峰步道與層層山巒。"),
    "hehuan-3": ("File:Taiwan Central Cross Island Highway 51.jpg", "合歡山區翠綠的高山草原。"),
    "shimen-1": ("File:石門山 Shimen Mountain - panoramio.jpg", "石門山步道沿著稜線通往山頂。"),
    "shimen-2": ("File:Cloud shadows in Hehuanshan.jpg", "合歡山區的雲影與盤山公路。"),
    "shimen-3": ("File:Shimen Mountain weisheng lu 1.jpg", "石門山日落，雲隙間透出金光。"),
    "beidawu-1": ("File:North Dawu Mountain - Cloudsea.jpg", "北大武山雲海，雲層像海浪般翻湧。"),
    "beidawu-2": ("File:North Dawu Mountain - Sunrise.jpg", "北大武山日出，鐵杉剪影映著霞光。"),
    "beidawu-3": ("File:Dawu Mt+Hunag Chung Yu黃中佑+17755.jpg", "北大武山壯闊的稜線與雲瀑。"),
    "data-1": ("File:阿里山脈 Alishan Range - panoramio.jpg", "阿里山山脈層層疊疊的綠色山巒。"),
    "data-2": ("File:塔山 Mt. Ta - panoramio.jpg", "往塔山方向的公路與遠山。"),
    "data-3": ("File:塔山野生動物-帝雉.jpg", "塔山森林裡的台灣特有種帝雉。"),
    "xingang-1": ("File:Taiwan 2009 East Coast Mountain Range FRD 6301.jpg", "海岸山脈的綠色丘陵與縱谷。"),
    "xingang-2": ("File:海岸山脈 Coastal Range - panoramio.jpg", "海岸山脈靠近太平洋一側的景色。"),
    "xingang-3": ("File:Taiwan 2009 East Coast Mountain Range FRD 6317.jpg", "從高處遠望海岸山脈與東部縱谷。"),
}
REMOTE_NAMES = ["yushan-1", "nanhu-1", "beidawu-1"]
FILM_SHOTS = ["yushan-1", "xueshan-1", "nanhu-1", "dabajian-1", "beidawu-1"]


def fetch(url: str) -> bytes:
    return urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=60).read()


def plain(html: str | None) -> str:
    text = re.sub(r"<[^>]+>", "", html or "").strip()
    return re.sub(r"\s+", " ", text) or "Wikimedia Commons 貢獻者"


def fetch_metadata(titles: list[str]) -> dict[str, dict]:
    result: dict[str, dict] = {}
    for i in range(0, len(titles), 20):
        chunk = titles[i : i + 20]
        params = {
            "action": "query", "titles": "|".join(chunk), "prop": "imageinfo",
            "iiprop": "url|size|extmetadata", "iiurlwidth": "1600", "format": "json",
        }
        data = json.loads(fetch("https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode(params)))
        aliases: dict[str, str] = {}
        for entry in data.get("query", {}).get("normalized", []):
            aliases[entry["to"]] = entry["from"]
        for entry in data.get("query", {}).get("redirects", []):
            aliases[entry["to"]] = aliases.get(entry["from"], entry["from"])
        for page in data["query"]["pages"].values():
            if "imageinfo" not in page:
                print("  ! missing:", page.get("title"))
                continue
            original = page["title"]
            while original in aliases:
                original = aliases[original]
            info = page["imageinfo"][0]
            md = info.get("extmetadata", {})
            result[original] = {
                "title": page["title"],
                "license": plain(md.get("LicenseShortName", {}).get("value")),
                "licenseURL": md.get("LicenseUrl", {}).get("value", ""),
                "artist": plain(md.get("Artist", {}).get("value")),
                "credit": plain(md.get("Credit", {}).get("value")),
                "descriptionURL": info.get("descriptionurl", ""),
                "thumbURL": info.get("thumburl", info.get("url", "")),
                "originalWidth": info.get("width"), "originalHeight": info.get("height"),
            }
    return result


def center_crop(im: Image.Image, ratio: float = 1.5) -> Image.Image:
    w, h = im.size
    if w / h > ratio:
        nw = int(h * ratio)
        left = (w - nw) // 2
        return im.crop((left, 0, left + nw, h))
    nh = int(w / ratio)
    top = (h - nh) // 2
    return im.crop((0, top, w, top + nh))


def write_imageset(name: str, image: Image.Image, jpg_quality: int = 84) -> Path:
    folder = ASSETS / f"{name}.imageset"
    folder.mkdir(parents=True, exist_ok=True)
    filename = f"{name}.jpg"
    image.convert("RGB").save(folder / filename, "JPEG", quality=jpg_quality, optimize=True, progressive=True)
    contents = {
        "images": [
            {"filename": filename, "idiom": "universal", "scale": "1x"},
            {"idiom": "universal", "scale": "2x"},
            {"idiom": "universal", "scale": "3x"},
        ],
        "info": {"author": "xcode", "version": 1},
    }
    (folder / "Contents.json").write_text(json.dumps(contents, indent=2) + "\n")
    return folder


def solid(name: str, color: str) -> Image.Image:
    return Image.new("RGB", (512, 512), color)


def color_icon(size: int, color: tuple[int, int, int], alpha: int = 255) -> Image.Image:
    """Turn the black SVG-rendered MDI glyph into a tinted transparent PNG."""
    src = TMP / "mountain_black.svg"
    outdir = TMP / "icon_out"
    outdir.mkdir(parents=True, exist_ok=True)
    rendered = outdir / "mountain_black.svg.png"
    if not rendered.exists():
        src.write_bytes(fetch(ICON_URL))
        subprocess.run(["qlmanage", "-t", "-s", "512", "-o", str(outdir), str(src)], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    mask = Image.open(rendered).convert("L").resize((size, size), Image.LANCZOS)
    alpha_data = Image.eval(mask, lambda v: 255 - v)  # black glyph -> opaque, white bg -> transparent
    if alpha != 255:
        alpha_data = alpha_data.point(lambda v: int(v * alpha / 255))
    icon = Image.new("RGBA", (size, size), color + (0,))
    icon.putalpha(alpha_data)
    return icon


def build_color_assets() -> None:
    def colorset(name: str, light: tuple[str, str, str], dark: tuple[str, str, str]) -> None:
        folder = ASSETS / f"{name}.colorset"
        folder.mkdir(parents=True, exist_ok=True)
        def comp(rgb: tuple[str, str, str]) -> dict:
            return {"alpha": "1.000", "blue": f"0x{rgb[2]}", "green": f"0x{rgb[1]}", "red": f"0x{rgb[0]}"}
        colors = [
            {"color": {"color-space": "srgb", "components": comp(light)}, "idiom": "universal"},
            {"appearances": [{"appearance": "luminosity", "value": "dark"}], "color": {"color-space": "srgb", "components": comp(dark)}, "idiom": "universal"},
        ]
        (folder / "Contents.json").write_text(json.dumps({"colors": colors, "info": {"author": "xcode", "version": 1}}, indent=2) + "\n")

    colorset("AccentColor", ("1E", "6B", "58"), ("6F", "D4", "B5"))
    colorset("LaunchBackground", ("12", "3B", "32"), ("12", "3B", "32"))
    (ASSETS / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n")


def build_photos() -> dict[str, dict]:
    TMP.mkdir(parents=True, exist_ok=True)
    ASSETS.mkdir(parents=True, exist_ok=True)
    REMOTE.mkdir(parents=True, exist_ok=True)
    (ASSETS / "Contents.json").write_text(json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n")
    build_color_assets()

    titles = list(dict.fromkeys(title for title, _ in PHOTO_PLAN.values()))
    print(f"Fetching metadata for {len(titles)} Commons files…")
    meta = fetch_metadata(titles)
    cache = TMP / "commons_cache"
    cache.mkdir(parents=True, exist_ok=True)
    saved: dict[str, dict] = {}
    for name, (title, caption) in PHOTO_PLAN.items():
        info = meta.get(title)
        if not info:
            print("  ! no metadata for", title)
            continue
        cache_file = cache / (re.sub(r"[^A-Za-z0-9._-]+", "_", title.replace("File:", ""))[:120])
        if not cache_file.exists():
            try:
                cache_file.write_bytes(fetch(info["thumbURL"]))
            except Exception as exc:  # try the original file if thumbnailing failed
                print("  ! thumbnail failed, trying original:", title, type(exc).__name__)
                cache_file.write_bytes(fetch("https://commons.wikimedia.org/wiki/Special:FilePath/" + urllib.parse.quote(title[5:]) + "?width=1600"))
        im = Image.open(BytesIO(cache_file.read_bytes())).convert("RGB")
        im = center_crop(im, 1.5)
        is_hero = name == "yushan-hero"
        target = (1600, 1067) if is_hero else (1200, 800)
        im = im.resize(target, Image.LANCZOS)
        write_imageset(name, im, jpg_quality=86 if is_hero else 84)
        if name in REMOTE_NAMES:
            center_crop(Image.open(BytesIO(cache_file.read_bytes())).convert("RGB"), 1.5).resize((900, 600), Image.LANCZOS).save(REMOTE / f"{name}.jpg", "JPEG", quality=82, optimize=True)
        saved[name] = {
            "asset": name, "caption": caption, "sourceTitle": info["title"],
            "artist": info["artist"], "license": info["license"], "licenseURL": info["licenseURL"],
            "descriptionURL": info["descriptionURL"],
        }
        print(f"  ✓ {name:12s} {info['license']:14s} {info['artist'][:28]}")
    (ROOT / "Tools/photo_meta.json").write_text(json.dumps(saved, ensure_ascii=False, indent=2) + "\n")
    return saved


def build_icon(photos: dict[str, dict]) -> None:
    bg_path = ASSETS / "yushan-1.imageset/yushan-1.jpg"
    bg = Image.open(bg_path).convert("RGB").resize((1024, 1024), Image.LANCZOS) if bg_path.exists() else Image.new("RGB", (1024, 1024), (18, 59, 50))
    bg = ImageEnhance.Color(bg).enhance(0.75)
    overlay = Image.new("RGBA", (1024, 1024), (10, 43, 36, 150))
    # subtle vertical gradient on top of the photo
    grad = Image.new("L", (1, 1024))
    grad.putdata([int(110 + 100 * (y / 1023)) for y in range(1024)])
    overlay.putalpha(grad.resize((1024, 1024)))
    bg = Image.alpha_composite(bg.convert("RGBA"), overlay)
    glyph = color_icon(620, (250, 247, 238))
    bg.alpha_composite(glyph, ((1024 - 620) // 2, (1024 - 620) // 2 - 18))
    draw = ImageDraw.Draw(bg)
    try:
        font = ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", 58)
        font_small = ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", 28)
        draw.text((512, 806), "島峰誌", font=font, fill=(250, 247, 238, 255), anchor="mm")
        draw.text((512, 862), "ISLAND PEAKS", font=font_small, fill=(240, 195, 106, 255), anchor="mm")
    except Exception as exc:
        print("  (icon text skipped)", exc)
    appicon = ASSETS / "AppIcon.appiconset"
    appicon.mkdir(parents=True, exist_ok=True)
    bg.convert("RGB").save(appicon / "AppIcon.png", "PNG", optimize=True)
    (appicon / "Contents.json").write_text(json.dumps({
        "images": [{"filename": "AppIcon.png", "idiom": "universal", "platform": "ios", "size": "1024x1024"}],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")

    mark_folder = ASSETS / "LaunchMark.imageset"
    mark_folder.mkdir(parents=True, exist_ok=True)
    for scale, size in (("1x", 240), ("2x", 480), ("3x", 720)):
        icon = color_icon(size, (250, 247, 238))
        icon.save(mark_folder / f"LaunchMark@{scale}.png", "PNG", optimize=True)
    (mark_folder / "Contents.json").write_text(json.dumps({
        "images": [{"filename": f"LaunchMark@{s}.png", "idiom": "universal", "scale": s} for s in ("1x", "2x", "3x")],
        "info": {"author": "xcode", "version": 1},
    }, indent=2) + "\n")
    print("  ✓ AppIcon.png + LaunchMark imageset")


def build_film(photos: dict[str, dict]) -> None:
    try:
        import imageio_ffmpeg
    except Exception as exc:
        print("  ! imageio-ffmpeg unavailable, skip film:", exc)
        return
    ffmpeg = imageio_ffmpeg.get_ffmpeg_exe()
    W, H, FPS = 1280, 720, 24
    shot_frames = 48
    xfade = 10
    names = [n for n in FILM_SHOTS if (ASSETS / f"{n}.imageset/{n}.jpg").exists()]
    frames_imgs = [Image.open(ASSETS / f"{n}.imageset/{n}.jpg").convert("RGB") for n in names]
    title_font = ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", 62)
    sub_font = ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", 30)
    tiny_font = ImageFont.truetype("/System/Library/Fonts/STHeiti Medium.ttc", 22)

    def shot_frame(im: Image.Image, i: int) -> Image.Image:
        t = i / max(shot_frames - 1, 1)
        # 3:2 source -> 16:9 canvas with a slow zoom & vertical drift
        zoom = 1.06 + 0.08 * t
        scale = max(W / im.width, H / im.height) * zoom
        nw, nh = int(im.width * scale), int(im.height * scale)
        resized = im.resize((nw, nh), Image.LANCZOS)
        x = int((nw - W) * (0.25 + 0.5 * t))
        y = int((nh - H) * (0.35 + 0.3 * t))
        frame = resized.crop((x, y, x + W, y + H)).convert("RGBA")
        # soft bottom cinematic gradient (vectorised with numpy)
        arr = np.zeros((H, W, 4), dtype=np.uint8)
        rows = np.clip((np.arange(H) - H * 0.55) / (H * 0.45), 0, 1) ** 1.6 * 150
        arr[:, :, 0], arr[:, :, 1], arr[:, :, 2] = 6, 20, 17
        arr[:, :, 3] = rows.astype(np.uint8)[:, None]
        frame = Image.alpha_composite(frame, Image.fromarray(arr, "RGBA"))
        return frame

    def draw_texts(frame: Image.Image, global_index: int) -> Image.Image:
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        total = len(names) * shot_frames - (len(names) - 1) * xfade
        # opening title fades out by frame 40
        if global_index < 44:
            fade = 1.0 if global_index < 26 else max(0.0, 1 - (global_index - 26) / 18)
            d.rectangle((0, 0, W, H), fill=(6, 24, 20, int(120 * fade)))
            d.text((W // 2, 310), "島 峰 誌", font=title_font, fill=(250, 247, 238, int(255 * fade)), anchor="mm")
            d.text((W // 2, 392), "把台灣的山，收進口袋裡", font=sub_font, fill=(240, 195, 106, int(255 * fade)), anchor="mm")
        # per-shot caption after the opening
        per_shot = [f"0{i + 1}  {m}" for i, m in enumerate(["玉山主峰 · 3,952 m", "雪山主峰 · 3,886 m", "南湖大山 · 3,742 m", "大霸尖山 · 3,492 m", "北大武山 · 3,092 m"][: len(names)])]
        for s in range(1, len(names)):  # opening title covers the first shot
            start = s * (shot_frames - xfade)
            local = global_index - start
            if 8 <= local < 40:
                alpha = min(1.0, (local - 8) / 8) * min(1.0, (40 - local) / 8)
                d.text((74, 612), per_shot[s], font=sub_font, fill=(250, 247, 238, int(255 * alpha)), anchor="lm")
                d.text((W - 74, 616), "ISLAND PEAKS", font=tiny_font, fill=(240, 195, 106, int(230 * alpha)), anchor="rm")
        return Image.alpha_composite(frame, layer).convert("RGB")

    total = len(names) * shot_frames - (len(names) - 1) * xfade
    out = ROOT / "IslandPeaks/Resources/mountain_film.mp4"
    cmd = [ffmpeg, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-an", "-c:v", "libx264", "-preset", "medium", "-crf", "24", "-pix_fmt", "yuv420p", "-movflags", "+faststart", str(out)]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for g in range(total):
        # find current shot and, during a crossfade, blend the next one in
        s = min(g // (shot_frames - xfade), len(names) - 1)
        start = s * (shot_frames - xfade)
        local = g - start
        cur = shot_frame(frames_imgs[s], min(local, shot_frames - 1))
        moving_into_next = s < len(names) - 1 and local >= shot_frames - xfade
        if moving_into_next:
            blend = (local - (shot_frames - xfade) + 1) / (xfade + 1)
            nxt = shot_frame(frames_imgs[s + 1], 0)
            cur = Image.blend(cur, nxt, blend)
        proc.stdin.write(draw_texts(cur, g).tobytes())
    proc.stdin.close()
    proc.wait()
    print(f"  ✓ mountain_film.mp4 ({total / FPS:.1f}s, {out.stat().st_size / 1024:.0f} KB)")


def copy_sounds() -> None:
    src = ROOT.parent / "AquaLab/AquaLab/Resources"
    for name in ["tap.wav", "pick.wav", "success.wav"]:
        if (src / name).exists():
            shutil.copy2(src / name, ROOT / "IslandPeaks/Resources" / name)
    if (src / "bubble.wav").exists():
        shutil.copy2(src / "bubble.wav", ROOT / "IslandPeaks/Resources/pop.wav")
    print("  ✓ CC0 sounds:", ", ".join(sorted(p.name for p in (ROOT / "IslandPeaks/Resources").glob("*.wav"))))


if __name__ == "__main__":
    photos = build_photos()
    build_icon(photos)
    build_film(photos)
    copy_sounds()
    print("done")
