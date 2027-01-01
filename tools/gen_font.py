"""Makes the bitmap Armenian fonts for watches with no Armenian watch font.

Needs Pillow, and Noto Sans Armenian (SIL Open Font License) from
https://github.com/google/fonts/tree/main/ofl/notosansarmenian:

    python3 tools/gen_font.py NotoSansArmenian.ttf
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
# Screen widths of the watches with no Armenian watch font.
WIDTHS = (176, 208, 218, 240, 260, 280, 390, 416, 454)
# Large, medium and small on a 454 px screen, matching Draw.armenian, and the smallest readable sizes.
BASE_SIZES = (44, 30, 24)
MIN_SIZES = (17, 13, 12)
# 1-bit screens can't antialias.
MONOCHROME = (176,)
NAMES = ("Large", "Medium", "Small")
CHARACTERS = [*range(0x20, 0x7F), *range(0x531, 0x557), *range(0x559, 0x58B), 0xAB, 0xBB, 0xB7, 0x2024, 0x2026]
SHEET_WIDTH = 512


def render(ttf, size, weight, folder, name, smooth):
    font = ImageFont.truetype(ttf, size)
    font.set_variation_by_name(weight)

    # Compare pixels too: at small sizes a real letter can be as big as the "missing" box.
    def shape(char):
        mask = font.getmask(char)
        return mask.size, bytes(mask), font.getlength(char)

    missing = shape(chr(0x10FFFF))
    ascent, descent = font.getmetrics()

    glyphs, x, y, row = [], 0, 0, 0
    for code in CHARACTERS:
        char = chr(code)
        if code != 0x20 and shape(char) == missing:
            continue
        left, top, right, bottom = font.getbbox(char)
        width, height = max(right - left, 1), max(bottom - top, 1)
        if x + width > SHEET_WIDTH:
            x, y, row = 0, y + row + 1, 0
        glyphs.append((code, x, y, width, height, left, top, round(font.getlength(char))))
        x += width + 1
        row = max(row, height)

    sheet = Image.new("L", (SHEET_WIDTH, y + row), 0)
    draw = ImageDraw.Draw(sheet)
    for code, gx, gy, _, _, left, top, _ in glyphs:
        draw.text((gx - left, gy - top), chr(code), font=font, fill=255)

    if not smooth:
        sheet = sheet.point(lambda value: 255 if value > 110 else 0)
    stem = f"armenian_{name.lower()}"
    sheet.save(os.path.join(folder, stem + ".png"), optimize=True)
    with open(os.path.join(folder, stem + ".fnt"), "w") as out:
        out.write(f'info face="NotoSansArmenian" size={size} bold=0 italic=0 charset="" unicode=1 '
                  "stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1\n")
        out.write(f"common lineHeight={ascent + descent} base={ascent} scaleW={sheet.width} "
                  f"scaleH={sheet.height} pages=1 packed=0\n")
        out.write(f'page id=0 file="{stem}.png"\nchars count={len(glyphs)}\n')
        for code, gx, gy, width, height, left, top, advance in glyphs:
            out.write(f"char id={code} x={gx} y={gy} width={width} height={height} "
                      f"xoffset={left} yoffset={top} xadvance={advance} page=0 chnl=15\n")


def main(ttf):
    for screen in WIDTHS:
        folder = os.path.join(ROOT, "fonts-armenian", str(screen))
        os.makedirs(folder, exist_ok=True)
        smooth = screen not in MONOCHROME
        entries = []
        for name, base, smallest in zip(NAMES, BASE_SIZES, MIN_SIZES):
            size = max(round(base * screen / 454), smallest)
            render(ttf, size, "Bold" if name == "Large" else "Regular", folder, name, smooth)
            entries.append(f'    <font id="Armenian{name}" filename="armenian_{name.lower()}.fnt" '
                           f'antialias="{str(smooth).lower()}"/>')
        with open(os.path.join(folder, "fonts.xml"), "w") as out:
            out.write("<fonts>\n" + "\n".join(entries) + "\n</fonts>\n")


if __name__ == "__main__":
    main(sys.argv[1])
