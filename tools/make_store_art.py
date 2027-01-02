"""Draws the launcher icons in icon/ and the Google Play icon and feature graphic in docs/store/graphics/.
Needs Pillow. The icons use art/icon/die_star.png. The feature graphic uses docs/store/graphics/screenshot-1-table.png."""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ICON = os.path.join(ROOT, "icon")
STORE = os.path.join(ROOT, "docs", "store", "graphics")
PURPLE = (126, 58, 200, 255)
WHITE = (244, 245, 249, 255)
CLEAR = (0, 0, 0, 0)
NIGHT = (23, 26, 36)
MUTED = (190, 196, 212)
SS = 4


# Outline of the star on the die in art/icon/die_star.png, as fractions of the picture.
STAR = [(0.300, 0.362), (0.373, 0.527), (0.524, 0.591), (0.409, 0.692), (0.430, 0.868),
        (0.288, 0.762), (0.152, 0.804), (0.178, 0.652), (0.078, 0.485), (0.222, 0.516)]

# Where the three visible faces meet, and the outer end of each edge.
CORNER = (0.585, 0.310)
EDGES = [(0.0, 0.180), (1.0, 0.120), (0.540, 1.0)]


def die(size):
    """The painted star die, scaled to a square of the given size."""
    img = Image.open(os.path.join(ROOT, "art", "icon", "die_star.png")).convert("RGBA")
    return img.resize((size, size), Image.LANCZOS)


def die_shape(size):
    """The same die as flat faces with the star cut out, for themed icons."""
    big = size * SS
    alpha = die(big).getchannel("A")
    d = ImageDraw.Draw(alpha)
    for x, y in EDGES:
        d.line([CORNER[0] * big, CORNER[1] * big, x * big, y * big], fill=0, width=int(big * 0.03))
    d.polygon([(x * big, y * big) for x, y in STAR], fill=0)
    img = Image.new("RGBA", (big, big), WHITE)
    img.putalpha(alpha)
    return img.resize((size, size), Image.LANCZOS)


def centred(canvas, mark):
    at = ((canvas.width - mark.width) // 2, (canvas.height - mark.height) // 2)
    canvas.alpha_composite(mark, at)
    return canvas


def launcher():
    # Adaptive layers: the mark stays inside the 264 px circle every launcher mask keeps.
    fg = centred(Image.new("RGBA", (432, 432), CLEAR), die(250))
    fg.save(os.path.join(ICON, "foreground.png"))
    mono = centred(Image.new("RGBA", (432, 432), CLEAR), die_shape(250))
    mono.save(os.path.join(ICON, "monochrome.png"))
    Image.new("RGBA", (432, 432), PURPLE).save(os.path.join(ICON, "background.png"))
    big = Image.new("RGBA", (192 * SS, 192 * SS), CLEAR)
    ImageDraw.Draw(big).rounded_rectangle([0, 0, 192 * SS - 1, 192 * SS - 1], radius=40 * SS, fill=PURPLE)
    centred(big.resize((192, 192), Image.LANCZOS), die(150)).save(os.path.join(ICON, "icon_192.png"))


def store():
    # Play rounds the corners itself, so the store icon is a full square.
    centred(Image.new("RGBA", (512, 512), PURPLE), die(390)).save(os.path.join(STORE, "icon-512.png"))
    shot = Image.open(os.path.join(STORE, "screenshot-1-table.png")).convert("RGB")
    table = shot.crop((40, 814, 1040, 1434))
    table = table.resize((560, 347), Image.LANCZOS)
    banner = Image.new("RGB", (1024, 500), NIGHT)
    mask = Image.new("L", table.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, table.width - 1, table.height - 1], radius=22, fill=255)
    banner.paste(table, (436, 76), mask)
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
