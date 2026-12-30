#!/usr/bin/env python3
"""Compose Medium figures and copy the screenshots/hero used by the landing page.

Usage: python3 Tools/make_medium_figures.py
Requires: Pillow. Run Tools/screenshots.sh for iPhone and iPad first.
"""
from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
SHOTS = ROOT / "docs/screenshots"
MEDIUM = ROOT / "docs/medium"
LANDING = ROOT / "landing/assets"
ASSETS = ROOT / "IslandPeaks/Resources/Assets.xcassets"

PHONE_HEIGHT = 1080
BG_LIGHT = (244, 239, 229)
BG_DARK = (9, 18, 15)


def rounded_mask(size: tuple[int, int], radius: int) -> Image.Image:
    mask = Image.new("L", size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius=radius, fill=255)
    return mask


def add_screen(canvas: Image.Image, path: Path, x: int, y: int, height: int, radius: int, shadow: bool = True) -> tuple[int, int]:
    im = Image.open(path).convert("RGB")
    width = round(im.width * height / im.height)
    im = im.resize((width, height), Image.LANCZOS)
    if shadow:
        pad = 38
        layer = Image.new("RGBA", (width + pad * 2, height + pad * 2), (0, 0, 0, 0))
        mask = rounded_mask((width, height), radius)
        shadow_layer = Image.new("RGBA", (width, height), (0, 0, 0, 0))
        shadow_layer.paste(Image.new("RGBA", (width, height), (0, 0, 0, 105)), (0, 0), mask)
        layer.alpha_composite(shadow_layer, (pad, pad + 18))
        layer = layer.filter(ImageFilter.GaussianBlur(20))
        canvas.paste(layer, (x - pad, y - pad), layer)
    canvas.paste(im, (x, y), rounded_mask((width, height), radius))
    return width, height


def compose(out_name: str, files: list[str], *, height: int, radius: int, bg: tuple[int, int, int], gap: int = 30, padding: int = 48, shadow: bool = True, quality: int = 88) -> None:
    paths = [SHOTS / f for f in files]
    missing = [p.name for p in paths if not p.exists()]
    if missing:
        raise SystemExit(f"missing screenshots: {', '.join(missing)} — run Tools/screenshots.sh first")
    widths = []
    for p in paths:
        im = Image.open(p)
        widths.append(round(im.width * height / im.height))
    total_w = sum(widths) + gap * (len(paths) - 1) + padding * 2
    total_h = height + padding * 2
    canvas = Image.new("RGB", (total_w, total_h), bg)
    x = padding
    for path, width in zip(paths, widths):
        add_screen(canvas, path, x, padding, height, radius, shadow=shadow)
        x += width + gap
    out = MEDIUM / out_name
    out.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out, "JPEG", quality=quality, optimize=True, progressive=True)
    print(f"  ✓ {out_name} {canvas.size[0]}×{canvas.size[1]} ({out.stat().st_size / 1024:.0f} KB)")


def copy_landing_assets() -> None:
    LANDING.mkdir(parents=True, exist_ok=True)
    # 網頁用縮圖：保留清晰度，但把 2–4 MB 的模擬器 PNG 壓成 150–300 KB 的 JPEG。
    copies = {
        "01-explore.png": ("phone-explore.jpg", 720),
        "03-peaks.png": ("phone-peaks.jpg", 720),
        "05-detail-yushan.png": ("phone-detail.jpg", 720),
        "08-gallery.png": ("phone-gallery.jpg", 720),
        "11-basecamp-film.png": ("phone-film.jpg", 720),
        "16-journal-all.png": ("phone-journal.jpg", 720),
    }
    for src, (dst, width) in copies.items():
        source = SHOTS / src
        if not source.exists():
            raise SystemExit(f"missing screenshot for landing page: {src}")
        im = Image.open(source).convert("RGB")
        height = round(im.height * width / im.width)
        im = im.resize((width, height), Image.LANCZOS)
        im.save(LANDING / dst, "JPEG", quality=86, optimize=True, progressive=True)
    hero = ASSETS / "yushan-1.imageset/yushan-1.jpg"
    shutil.copy2(hero, LANDING / "hero.jpg")
    icon = Image.open(ASSETS / "AppIcon.appiconset/AppIcon.png").convert("RGB").resize((128, 128), Image.LANCZOS)
    icon.save(LANDING / "favicon.png", "PNG", optimize=True)
    for old in LANDING.glob("*.png"):
        if old.name != "favicon.png":
            old.unlink()
    print(f"  ✓ optimised {len(copies)} screenshots + hero.jpg + favicon.png into landing/assets/")


def main() -> None:
    MEDIUM.mkdir(parents=True, exist_ok=True)
    compose("fig1.jpg", ["01-explore.png", "03-peaks.png", "05-detail-yushan.png"], height=PHONE_HEIGHT, radius=38, bg=BG_LIGHT)
    compose("fig2.jpg", ["02-explore-featured.png", "17-community.png", "08-gallery.png"], height=PHONE_HEIGHT, radius=38, bg=BG_LIGHT)
    compose("fig3.jpg", ["03-peaks.png", "04-peaks-search.png", "15-journal.png"], height=PHONE_HEIGHT, radius=38, bg=BG_LIGHT)
    compose("fig4.jpg", ["06-detail-film-look.png", "07-detail-route.png", "16-journal-all.png"], height=PHONE_HEIGHT, radius=38, bg=BG_LIGHT)
    compose("fig5.jpg", ["11-basecamp-film.png", "12-basecamp-packing.png", "14-webview.png"], height=PHONE_HEIGHT, radius=38, bg=BG_LIGHT)
    compose("fig6.jpg", ["18-dark-explore.png", "19-dark-detail.png", "20-dark-film.png", "21-dark-journal.png"], height=980, radius=38, bg=BG_DARK, gap=24, padding=44, quality=86)
    copy_landing_assets()
    print("done")


if __name__ == "__main__":
    main()
