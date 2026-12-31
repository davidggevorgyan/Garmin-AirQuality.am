"""Makes the app icon from the wind and mountain emblem of the airquality.am logo.

    python3 tools/gen_icon.py

The logo's nested transforms are flattened into one path, which the Connect IQ
SVG rasteriser handles reliably.
"""
import pathlib
import re
import urllib.request
import xml.etree.ElementTree as ET

from gen_stations import VERSION

URL = "https://airquality.am/img/airquality-am-logo-w.svg"
OUTPUT = pathlib.Path(__file__).resolve().parent.parent / "resources" / "drawables" / "icon.svg"
PARTS = ("PrimitiveArarat", "PrimitiveWind")
SIZE = 1000
MARGIN = 20


def multiply(outer, inner):
    a, b, c, d, e, f = outer
    g, h, i, j, k, l = inner
    return (a * g + c * h, b * g + d * h, a * i + c * j, b * i + d * j,
            a * k + c * l + e, b * k + d * l + f)


def emblem(node, matrix=(1, 0, 0, 1, 0, 0), inside=False):
    """Yields the path commands of the emblem, with points in logo coordinates."""
    transform = node.get("transform")
    if transform:
        matrix = multiply(matrix, [float(v) for v in re.findall(r"[-\d.e]+", transform[len("matrix"):])])
    inside = inside or node.get("id") in PARTS
    if inside and node.tag.endswith("path"):
        a, b, c, d, e, f = matrix
        for command, body in re.findall(r"([A-Za-z])([^A-Za-z]*)", node.get("d")):
            if command not in "MCZ":
                raise ValueError(f"unsupported path command {command}")
            values = [float(v) for v in re.findall(r"-?(?:\d+\.?\d*|\.\d+)", body)]
            yield command, [(a * x + c * y + e, b * x + d * y + f)
                            for x, y in zip(values[::2], values[1::2])]
    for child in node:
        yield from emblem(child, matrix, inside)


def icon(logo):
    commands = list(emblem(ET.fromstring(logo)))
    xs, ys = zip(*(point for _, points in commands for point in points))
    scale = (SIZE - 2 * MARGIN) / max(max(xs) - min(xs), max(ys) - min(ys))
    left = (SIZE - (max(xs) - min(xs)) * scale) / 2 - min(xs) * scale
    top = (SIZE - (max(ys) - min(ys)) * scale) / 2 - min(ys) * scale
    path = "".join(
        command + " ".join(f"{x * scale + left:.1f},{y * scale + top:.1f}" for x, y in points)
        for command, points in commands)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="65" height="65" viewBox="0 0 {SIZE} {SIZE}">\n'
            f'  <path fill="#FFFFFF" d="{path}"/>\n'
            '</svg>\n')


def main():
    request = urllib.request.Request(URL, headers={"User-Agent": f"GarminAirQuality-icon/{VERSION}"})
    with urllib.request.urlopen(request, timeout=30) as response:
        OUTPUT.write_text(icon(response.read()))


if __name__ == "__main__":
    main()
