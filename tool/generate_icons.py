#!/usr/bin/env python3
"""Regenerate MiniGlass launcher icons from the hand-built pixel sprite."""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
ART = 32
WHITE = (255, 255, 255)
BLACK = (0, 0, 0)


def build_grid() -> list[list[tuple[int, int, int]]]:
    grid = [[BLACK for _ in range(ART)] for _ in range(ART)]

    def put(x: int, y: int) -> None:
        if 0 <= x < ART and 0 <= y < ART:
            grid[y][x] = WHITE

    def fill_row(y: int, x0: int, x1: int) -> None:
        for x in range(x0, x1 + 1):
            put(x, y)

    # Top and bottom bars.
    for y in (4, 5, 26, 27):
        fill_row(y, 7, 24)

    # Top glass rim and tapered walls.
    fill_row(6, 9, 22)
    for y in range(7, 16):
        t = (y - 7) / 8
        half = round(7 - 6 * t)
        left = 16 - half
        right = 15 + half
        put(left, y)
        put(right, y)
        if y >= 10:
            fill_row(y, left + 1, right - 1)

    # Bottom tapered walls and pile.
    for y in range(16, 26):
        t = (y - 16) / 9
        half = round(1 + 6 * t)
        left = 16 - half
        right = 15 + half
        put(left, y)
        put(right, y)
        if y >= 23:
            fill_row(y, left + 1, right - 1)

    # Falling stream through the neck.
    for y in range(16, 23):
        put(15, y)
        if y < 18:
            put(16, y)

    return grid


def icon(size: int) -> Image.Image:
    grid = build_grid()
    src = Image.new("RGB", (ART, ART), BLACK)
    for y, row in enumerate(grid):
        for x, color in enumerate(row):
            src.putpixel((x, y), color)
    return src.resize((size, size), Image.Resampling.NEAREST)


def main() -> None:
    android = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    for folder, size in android.items():
        path = ROOT / "android/app/src/main/res" / folder / "ic_launcher.png"
        icon(size).save(path)

    ios_dir = ROOT / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
    ios = {
        "Icon-App-20x20@1x.png": 20,
        "Icon-App-20x20@2x.png": 40,
        "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29,
        "Icon-App-29x29@2x.png": 58,
        "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40,
        "Icon-App-40x40@2x.png": 80,
        "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120,
        "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76,
        "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for name, size in ios.items():
        icon(size).save(ios_dir / name)

    icon(512).save(ROOT / "tool/icon_preview.png")


if __name__ == "__main__":
    main()
