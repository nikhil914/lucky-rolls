"""Draws the launcher icons in icon/ and the Google Play icon and feature graphic in docs/store/graphics/.
Needs Pillow. The feature graphic uses docs/store/graphics/screenshot-1-table.png."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ICON = os.path.join(ROOT, "icon")
STORE = os.path.join(ROOT, "docs", "store", "graphics")
PURPLE = (126, 58, 200, 255)
WHITE = (244, 245, 249, 255)
RED = (236, 80, 80, 255)
CLEAR = (0, 0, 0, 0)
NIGHT = (23, 26, 36)
MUTED = (190, 196, 212)
SS = 4


def die(size, face, pip):
    """A die showing five, drawn at 4x and scaled down."""
    big = size * SS
    img = Image.new("RGBA", (big, big), CLEAR)
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([0, 0, big - 1, big - 1], radius=big * 0.2, fill=face)
    r = big * 0.098
    for x, y in [(0.24, 0.24), (0.76, 0.24), (0.5, 0.5), (0.24, 0.76), (0.76, 0.76)]:
        box = [big * x - r, big * y - r, big * x + r, big * y + r]
        d.ellipse(box, fill=pip)
    return img.resize((size, size), Image.LANCZOS)


def centred(canvas, mark):
    at = ((canvas.width - mark.width) // 2, (canvas.height - mark.height) // 2)
    canvas.alpha_composite(mark, at)
    return canvas


def launcher():
    # Adaptive layers: the mark stays inside the 264 px circle every launcher mask keeps.
    fg = centred(Image.new("RGBA", (432, 432), CLEAR), die(196, WHITE, RED))
    fg.save(os.path.join(ICON, "foreground.png"))
    mono = centred(Image.new("RGBA", (432, 432), CLEAR), die(196, WHITE, CLEAR))
    mono.save(os.path.join(ICON, "monochrome.png"))
    Image.new("RGBA", (432, 432), PURPLE).save(os.path.join(ICON, "background.png"))
    big = Image.new("RGBA", (192 * SS, 192 * SS), CLEAR)
    ImageDraw.Draw(big).rounded_rectangle([0, 0, 192 * SS - 1, 192 * SS - 1], radius=40 * SS, fill=PURPLE)
    centred(big.resize((192, 192), Image.LANCZOS), die(116, WHITE, RED)).save(os.path.join(ICON, "icon_192.png"))


def store():
    # Play rounds the corners itself, so the store icon is a full square.
    centred(Image.new("RGBA", (512, 512), PURPLE), die(300, WHITE, RED)).save(os.path.join(STORE, "icon-512.png"))
    shot = Image.open(os.path.join(STORE, "screenshot-1-table.png")).convert("RGB")
    table = shot.crop((40, 754, 1040, 1450))
    table = table.resize((560, 390), Image.LANCZOS)
    banner = Image.new("RGB", (1024, 500), NIGHT)
    mask = Image.new("L", table.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, table.width - 1, table.height - 1], radius=22, fill=255)
    banner.paste(table, (436, 55), mask)
    d = ImageDraw.Draw(banner)
    font = os.path.join(ROOT, "kit", "Fredoka.ttf")
    title = ImageFont.truetype(font, 92)
    title.set_variation_by_axes([600, 100])
    line = ImageFont.truetype(font, 30)
    line.set_variation_by_axes([400, 100])
    d.text((48, 118), "Lucky", font=title, fill=WHITE[:3])
    d.text((48, 208), "Rolls", font=title, fill=(178, 124, 240))
    d.text((50, 326), "Roll. Hold. Bend the rules.", font=line, fill=MUTED)
    banner.save(os.path.join(STORE, "feature-graphic.png"))


if __name__ == "__main__":
    os.makedirs(STORE, exist_ok=True)
    launcher()
    store()
