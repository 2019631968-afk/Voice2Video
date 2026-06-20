from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import math

ROOT = Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"
ICONSET = BUILD / "AppIcon.iconset"
SOURCE_ICON = ROOT / "Resources" / "AppIconSource.png"
ICONSET.mkdir(parents=True, exist_ok=True)


def rounded_mask(size, radius):
    mask = Image.new("L", (size, size), 0)
    draw = ImageDraw.Draw(mask)
    draw.rounded_rectangle((0, 0, size, size), radius=radius, fill=255)
    return mask


def lerp(a, b, t):
    return int(a + (b - a) * t)


def make_gradient(size):
    bg = Image.new("RGBA", (size, size), (0, 0, 0, 255))
    pix = bg.load()

    left = (58, 232, 188)
    right = (20, 126, 247)
    top = (132, 245, 218)
    bottom = (8, 95, 218)

    for y in range(size):
        ny = y / (size - 1)
        for x in range(size):
            nx = x / (size - 1)
            horizontal = tuple(lerp(left[i], right[i], nx) for i in range(3))
            vertical = tuple(lerp(top[i], bottom[i], ny) for i in range(3))
            glow = max(0, 1 - math.hypot(nx - 0.30, ny - 0.18) * 1.55)
            r = min(255, int(horizontal[0] * 0.64 + vertical[0] * 0.36 + 26 * glow))
            g = min(255, int(horizontal[1] * 0.64 + vertical[1] * 0.36 + 30 * glow))
            b = min(255, int(horizontal[2] * 0.64 + vertical[2] * 0.36 + 18 * glow))
            pix[x, y] = (r, g, b, 255)

    return bg


def make_base(size=1024):
    if SOURCE_ICON.exists():
        return make_base_from_source(size)

    icon = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    mask = rounded_mask(size, int(size * 0.225))

    bg = make_gradient(size)

    ambient = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    adraw = ImageDraw.Draw(ambient)
    adraw.ellipse(
        (int(size * -0.08), int(size * -0.08), int(size * 0.62), int(size * 0.58)),
        fill=(255, 255, 255, 42),
    )
    ambient = ambient.filter(ImageFilter.GaussianBlur(int(size * 0.065)))
    bg.alpha_composite(ambient)

    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    panel = (
        int(size * 0.13),
        int(size * 0.18),
        int(size * 0.87),
        int(size * 0.77),
    )
    sdraw.rounded_rectangle(
        (panel[0] + int(size * 0.025), panel[1] + int(size * 0.032), panel[2] + int(size * 0.025), panel[3] + int(size * 0.032)),
        radius=int(size * 0.14),
        fill=(0, 44, 96, 95),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(int(size * 0.035)))
    bg.alpha_composite(shadow)

    draw = ImageDraw.Draw(bg)
    stroke_width = max(8, size // 34)
    panel_stroke = (235, 255, 255, 132)
    panel_shadow = (4, 72, 168, 60)

    draw.rounded_rectangle(
        panel,
        radius=int(size * 0.14),
        outline=panel_shadow,
        width=stroke_width + max(2, size // 140),
    )
    draw.rounded_rectangle(
        panel,
        radius=int(size * 0.14),
        outline=panel_stroke,
        width=stroke_width,
    )

    # Keep the lower-left and lower-right corners open, echoing an audio/video frame.
    cut = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cut_draw = ImageDraw.Draw(cut)
    cut_draw.line(
        (int(size * 0.25), int(size * 0.77), int(size * 0.39), int(size * 0.77)),
        fill=(0, 0, 0, 0),
        width=stroke_width + max(6, size // 45),
    )

    wave_color = (255, 255, 255, 238)
    center_x = size * 0.50
    mid_y = size * 0.47
    bar_w = max(16, int(size * 0.045))
    gap = int(size * 0.036)
    heights = [0.24, 0.40, 0.54, 0.34, 0.82, 0.44, 0.52, 0.39, 0.24]
    start_x = int(center_x - ((len(heights) * bar_w + (len(heights) - 1) * gap) / 2))

    for index, height in enumerate(heights):
        x = start_x + index * (bar_w + gap)
        h = int(size * height * 0.46)
        y1 = int(mid_y - h / 2)
        y2 = int(mid_y + h / 2)
        draw.rounded_rectangle(
            (x, y1, x + bar_w, y2),
            radius=bar_w // 2,
            fill=wave_color,
        )

    play = [
        (int(size * 0.47), int(size * 0.70)),
        (int(size * 0.47), int(size * 0.83)),
        (int(size * 0.59), int(size * 0.765)),
    ]
    play_layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pdraw = ImageDraw.Draw(play_layer)
    pdraw.polygon(play, fill=(165, 255, 218, 235))
    play_layer = play_layer.filter(ImageFilter.GaussianBlur(0.25))
    bg.alpha_composite(play_layer)

    shine = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    shdraw = ImageDraw.Draw(shine)
    shdraw.rounded_rectangle(
        (int(size * 0.09), int(size * 0.05), int(size * 0.91), int(size * 0.45)),
        radius=int(size * 0.19),
        fill=(255, 255, 255, 24),
    )
    shine = shine.filter(ImageFilter.GaussianBlur(int(size * 0.05)))
    bg.alpha_composite(shine)

    icon.paste(bg, (0, 0), mask)
    return icon


def make_base_from_source(size=1024):
    source = Image.open(SOURCE_ICON).convert("RGBA")
    w, h = source.size

    # Crop to the rounded-square app icon body, removing the outer generated background.
    side = int(min(w, h) * 0.79)
    left = (w - side) // 2
    top = int(h * 0.095)
    if top + side > h:
        top = (h - side) // 2

    cropped = source.crop((left, top, left + side, top + side))
    cropped = cropped.resize((size, size), Image.Resampling.LANCZOS)

    # Slightly zoom in so the icon feels full-bleed rather than placed inside a frame.
    zoom = int(size * 1.035)
    full = cropped.resize((zoom, zoom), Image.Resampling.LANCZOS)
    offset = (size - zoom) // 2

    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.alpha_composite(full, (offset, offset))
    mask = rounded_mask(size, int(size * 0.225))

    final = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    final.paste(canvas, (0, 0), mask)
    return final


base = make_base()
sizes = {
    "icon_16x16.png": 16,
    "icon_16x16@2x.png": 32,
    "icon_32x32.png": 32,
    "icon_32x32@2x.png": 64,
    "icon_128x128.png": 128,
    "icon_128x128@2x.png": 256,
    "icon_256x256.png": 256,
    "icon_256x256@2x.png": 512,
    "icon_512x512.png": 512,
    "icon_512x512@2x.png": 1024,
}

for name, icon_size in sizes.items():
    base.resize((icon_size, icon_size), Image.Resampling.LANCZOS).save(ICONSET / name)

BUILD.mkdir(exist_ok=True)
base.save(BUILD / "AppIcon-preview.png")
print(ICONSET)
