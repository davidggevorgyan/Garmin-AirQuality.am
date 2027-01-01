import glob
import os
import re
import unittest

FONTS = os.path.join(os.path.dirname(__file__), "..", "fonts-armenian", "*", "*.fnt")
LETTERS = {*range(0x531, 0x557), *range(0x561, 0x588)}


class FontsTest(unittest.TestCase):
    def test_every_font_has_every_armenian_letter(self):
        fonts = glob.glob(FONTS)
        self.assertTrue(fonts)
        for path in fonts:
            with open(path) as font:
                codes = {int(code) for code in re.findall(r"char id=(\d+)", font.read())}
            self.assertEqual([hex(c) for c in sorted(LETTERS - codes)], [], path)


if __name__ == "__main__":
    unittest.main()
