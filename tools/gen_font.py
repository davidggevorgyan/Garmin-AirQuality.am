"""Makes the bitmap Armenian fonts for Venu 3, which has no Armenian watch font.

Needs Pillow, and Noto Sans Armenian (SIL Open Font License) from
https://github.com/google/fonts/tree/main/ofl/notosansarmenian:

    python3 tools/gen_font.py NotoSansArmenian.ttf
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.join(os.path.dirname(__file__), "..")
# Pixel sizes matching Draw.armenian: large, medium, small.
SIZES = {"fonts-venu3": (44, 30, 24), "fonts-venu3s": (38, 26, 21)}
NAMES = ("Large", "Medium", "Small")
CHARACTERS = [*range(0x20, 0x7F), *range(0x531, 0x557), *range(0x559, 0x58B), 0xAB, 0xBB, 0xB7, 0x2024, 0x2026]
SHEET_WIDTH = 512


def render(ttf, size, weight, folder, name):
    font = ImageFont.truetype(ttf, size)
    font.set_variation_by_name(weight)
    missing = font.getmask(chr(0x10FFFF)).getbbox(), font.getlength(chr(0x10FFFF))
    ascent, descent = font.getmetrics()

    glyphs, x, y, row = [], 0, 0, 0
    for code in CHARACTERS:
        char = chr(code)
        if code != 0x20 and (font.getmask(char).getbbox(), font.getlength(char)) == missing:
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
    for folder_name, sizes in SIZES.items():
        folder = os.path.join(ROOT, folder_name)
        os.makedirs(folder, exist_ok=True)
        entries = []
        for name, size in zip(NAMES, sizes):
            render(ttf, size, "Bold" if name == "Large" else "Regular", folder, name)
            entries.append(f'    <font id="Armenian{name}" filename="armenian_{name.lower()}.fnt" antialias="true"/>')
        with open(os.path.join(folder, "fonts.xml"), "w") as out:
            out.write("<fonts>\n" + "\n".join(entries) + "\n</fonts>\n")


if __name__ == "__main__":
    main(sys.argv[1])
