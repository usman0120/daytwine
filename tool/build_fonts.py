"""Builds the two bundled fonts from the original Google Fonts files (both OFL).

Readex Pro has no glyphs for 13 Urdu letters, so Latin text uses Readex Pro and all
Arabic-script text uses Noto Sans Arabic. Splitting them this way keeps each word in one font.

Usage: python tool/build_fonts.py <ReadexPro.ttf> <NotoSansArabic.ttf> <output folder>
"""
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

URDU = "ابپتٹثجچحخدڈذرڑزژسشصضطظعغفقکگلمنںوؤہۂھءیئےۓ۔،؟؛ًٌٍَُِّْٰ۰۱۲۳۴۵۶۷۸۹"
JOINERS = {0x200C, 0x200D, 0x200E, 0x200F}


def is_arabic(c):
    return (0x600 <= c <= 0x6FF or 0x750 <= c <= 0x77F or 0x870 <= c <= 0x8FF
            or 0xFB50 <= c <= 0xFDFF or 0xFE70 <= c <= 0xFEFF)


def build(source, keep, fixed_axes, out):
    font = TTFont(source)
    options = subset.Options()
    options.layout_features = ["*"]
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=[c for c in font.getBestCmap() if keep(c)])
    subsetter.subset(font)
    font.save(out)
    instancer.instantiateVariableFont(TTFont(out), fixed_axes).save(out)
    return set(TTFont(out).getBestCmap())


readex, noto, folder = sys.argv[1:4]
have = build(readex, lambda c: not is_arabic(c), {"HEXP": 0}, f"{folder}/ReadexPro.ttf")
have |= build(noto, lambda c: is_arabic(c) or c in JOINERS, {"wdth": 100},
              f"{folder}/NotoSansArabic.ttf")
missing = [c for c in URDU if ord(c) not in have]
print("missing Urdu letters:", missing)
sys.exit(1 if missing else 0)
