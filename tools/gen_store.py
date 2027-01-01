"""Makes the Connect IQ Store images from the app icon (needs Pillow).

    python3 tools/gen_store.py
"""
import math
import pathlib
import re

from PIL import Image, ImageChops, ImageDraw, ImageFont

ROOT = pathlib.Path(__file__).resolve().parent.parent
ICON = ROOT / "resources" / "drawables" / "icon.svg"
STORE = ROOT / "store"
FONT = "/System/Library/Fonts/Helvetica.ttc"
COLORS = ["#6BE241", "#FBE64C", "#F18532", "#CA3B31", "#843E97", "#711422"]
SCALE = 4


def emblem(size):
    """A mask of the emblem in the icon SVG, which only uses M, C and Z."""
    mask = Image.new("1", (size, size))
    points = []
    for command, body in re.findall(r"([MCZ])([^MCZ]*)", re.search(r' d="([^"]+)"', ICON.read_text())[1]):
        values = [float(v) * size / 1000 for v in re.findall(r"-?[\d.]+", body)]
        pairs = list(zip(values[::2], values[1::2]))
        if command == "M":
            points = pairs
        elif command == "C":
            for i in range(0, len(pairs), 3):
                curve = [points[-1], *pairs[i:i + 3]]
                for step in range(1, 17):
                    t = step / 16
                    weights = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3)
                    points.append(tuple(sum(w * p[axis] for w, p in zip(weights, curve)) for axis in (0, 1)))
        else:
            shape = Image.new("1", (size, size))
            ImageDraw.Draw(shape).polygon(points, fill=1)
            mask = ImageChops.logical_xor(mask, shape)
    return mask.convert("L")


def gauge(draw, centre, radius, width):
    """The app's six colour segments, clockwise from the lower left."""
    sweep = 270 / len(COLORS)
    box = [centre[0] - radius, centre[1] - radius, centre[0] + radius, centre[1] + radius]
    for i, color in enumerate(COLORS):
        draw.arc(box, 135 + i * sweep + 1, 135 + (i + 1) * sweep - 1, fill=color, width=width)


def canvas(width, height):
    image = Image.new("RGB", (width * SCALE, height * SCALE), "black")
    return image, ImageDraw.Draw(image)


def save(image, name):
    size = (image.width // SCALE, image.height // SCALE)
    image.resize(size, Image.LANCZOS).save(STORE / name, optimize=True)


def main():
    STORE.mkdir(exist_ok=True)

    image, draw = canvas(500, 500)
    image.paste("white", (60 * SCALE, 60 * SCALE), emblem(380 * SCALE))
    save(image, "icon-500.png")

    image, draw = canvas(1440, 720)
    centre = (360 * SCALE, 400 * SCALE)
    gauge(draw, centre, 270 * SCALE, 40 * SCALE)
    image.paste("white", (centre[0] - 170 * SCALE, centre[1] - 170 * SCALE), emblem(340 * SCALE))
    for text, size, y, color, bold in (("Air quality", 120, 250, "white", 1),
                                       ("near you in Armenia", 60, 380, "white", 0),
                                       ("Unofficial app · data from airquality.am", 36, 480, "#AAAAAA", 0)):
        font = ImageFont.truetype(FONT, size * SCALE, index=bold)
        draw.text((700 * SCALE, y * SCALE), text, font=font, fill=color, anchor="lm")
    save(image, "banner-1440x720.png")


if __name__ == "__main__":
    main()
