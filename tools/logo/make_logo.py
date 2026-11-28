#!/usr/bin/env python3
"""Generate the milkymist-rs logo (SVG + PNG) from code.

The mark is a picture of the idea behind the whole project, the feedback
loop: each frame is the previous frame zoomed in and rotated a little,
darkened, with a fresh waveform drawn on top. Here that is nine squares,
each 82 % the size of the last and turned 9°, fading from the newest
(cyan, bright, inside) to the oldest (magenta, dim, outside), with a sound
wave across the middle.

The wordmark's letters are converted to outlines (Inter SemiBold, SIL Open
Font License), so the SVG looks the same everywhere without the font.

Run:  python3 tools/logo/make_logo.py      (needs fontTools; rsvg-convert for PNGs)
Writes docs/assets/: logo-mark.svg, logo-dark.svg (light text, for dark
backgrounds), logo-light.svg (dark text), and PNG renders of each.
"""
import math
import pathlib
import shutil
import subprocess

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = ROOT / "docs" / "assets"
FONT = "/usr/share/fonts/opentype/inter/Inter-SemiBold.otf"

MAGENTA = (255, 60, 172)
CYAN = (43, 210, 255)
BG = "#0b0b14"


def mix(a, b, t):
    return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def mark(size=512):
    """The square mark on its dark tile, as SVG elements (viewBox 0 0 512 512)."""
    c = size / 2
    parts = [f'<rect width="{size}" height="{size}" rx="{size * 0.22:.1f}" fill="{BG}"/>']
    n = 9
    half = size * 0.36
    for i in range(n):  # oldest (outside, largest) first, newest drawn last
        t = i / (n - 1)  # 0 = oldest, 1 = newest
        s = half * 0.82**i
        a = math.radians(9 * i)
        pts = []
        for k in range(4):
            ang = a + math.pi / 4 + k * math.pi / 2
            r = s * math.sqrt(2)
            pts.append(f"{c + r * math.cos(ang):.2f},{c + r * math.sin(ang):.2f}")
        width = size * (0.012 + 0.010 * t)
        opacity = 0.45 + 0.55 * t
        parts.append(
            f'<polygon points="{" ".join(pts)}" fill="none" stroke="{mix(MAGENTA, CYAN, t)}" '
            f'stroke-width="{width:.2f}" stroke-linejoin="round" opacity="{opacity:.2f}"/>'
        )
    # The waveform: a decaying sine across the middle, like a bass hit.
    pts = []
    x0, x1 = size * 0.14, size * 0.86
    for k in range(121):
        u = k / 120
        x = x0 + (x1 - x0) * u
        env = math.sin(math.pi * u) ** 1.5
        y = c - size * 0.10 * env * math.sin(2 * math.pi * 3.5 * u)
        pts.append(f"{x:.2f},{y:.2f}")
    wave = " ".join(pts)
    parts.append(
        f'<polyline points="{wave}" fill="none" stroke="{mix(MAGENTA, CYAN, 0.5)}" '
        f'stroke-width="{size * 0.05:.1f}" stroke-linecap="round" stroke-linejoin="round" opacity="0.35"/>'
    )
    parts.append(
        f'<polyline points="{wave}" fill="none" stroke="#ffffff" stroke-width="{size * 0.018:.1f}" '
        f'stroke-linecap="round" stroke-linejoin="round"/>'
    )
    return "\n  ".join(parts)


def text_path(text, height):
    """Outline of `text` with cap height ≈ `height`; returns (d, width)."""
    font = TTFont(FONT)
    gs = font.getGlyphSet()
    cmap = font.getBestCmap()
    upm = font["head"].unitsPerEm
    cap = font["OS/2"].sCapHeight or upm * 0.7
    k = height / cap
    pen = SVGPathPen(gs)
    x = 0.0
    for ch in text:
        g = cmap[ord(ch)]
        # Flip y (fonts are y-up) and place the baseline at y = height.
        tp = TransformPen(pen, (k, 0, 0, -k, x * k, height))
        gs[g].draw(tp)
        x += gs[g].width
    return pen.getCommands(), x * k


def write(name, body, w, h):
    (OUT / name).write_text(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h:.0f}" '
        f'width="{w:.0f}" height="{h:.0f}" role="img" aria-label="milkymist-rs">\n  {body}\n</svg>\n'
    )


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    write("logo-mark.svg", mark(), 512, 512)
    d_name, w_name = text_path("milkymist", 120)
    d_rs, w_rs = text_path("-rs", 120)
    gap = 60
    tile = 240
    for name, ink in [("logo-dark.svg", "#f4f4fa"), ("logo-light.svg", "#14141f")]:
        x_text = tile + gap
        body = (
            f'<g transform="scale({tile / 512})">\n  {mark()}\n  </g>\n'
            f'  <g transform="translate({x_text},{(tile - 120) / 2 - 18})">'
            f'<path d="{d_name}" fill="{ink}"/>'
            f'<g transform="translate({w_name + 6},0)"><path d="{d_rs}" fill="{mix(MAGENTA, CYAN, 0.55)}"/></g></g>'
        )
        write(name, body, x_text + w_name + 6 + w_rs + 10, tile)
    if shutil.which("rsvg-convert"):
        for svg, width in [("logo-mark.svg", 512), ("logo-dark.svg", 1200), ("logo-light.svg", 1200)]:
            subprocess.run(
                ["rsvg-convert", "-w", str(width), "-o", str(OUT / svg.replace(".svg", ".png")), str(OUT / svg)],
                check=True,
            )


if __name__ == "__main__":
    main()
