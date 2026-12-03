"""Makes the worksheet fonts for the scripts Roboto lacks (Japanese, Korean,
Arabic): static Regular and Bold instances of Google's Noto Sans variable
fonts (SIL OFL 1.1, OFL-<family>.txt), cut down to the characters the site
uses. A whole Japanese or Korean font is about 10 MB; the cut ones are a
few hundred KB, and the PDFs embed only the glyphs they print.

usage: python tools/site_gen/fonts/make_fonts.py
       (needs fontTools: pip install fonttools; downloads the fonts)

site_gen refuses to build when a lesson or copy.dart brings a character the
fonts lack, and tells you to run this again.
"""
import io
import pathlib
import sys
import urllib.request

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
GOOGLE_FONTS = "https://github.com/google/fonts/raw/main/ofl"
ASCII = range(0x20, 0x7F)
LATIN1 = range(0xA0, 0x100)
PUNCTUATION = range(0x2010, 0x2028)
# family -> (variable font in google/fonts, ranges always kept, ranges kept
# only for the characters the site uses)
FAMILIES = {
    "NotoSansJP": ("notosansjp/NotoSansJP%5Bwght%5D.ttf",
                   [ASCII, LATIN1, PUNCTUATION, range(0x3000, 0x3100), range(0xFF01, 0xFF5F)],
                   [range(0x3400, 0x4DC0), range(0x4E00, 0xA000), range(0xF900, 0xFB00),
                    range(0xFF00, 0xFFF0)]),
    "NotoSansKR": ("notosanskr/NotoSansKR%5Bwght%5D.ttf",
                   [ASCII, LATIN1, PUNCTUATION, range(0x3000, 0x3040), range(0x3131, 0x318F)],
                   [range(0xAC00, 0xD7A4), range(0x1100, 0x1200), range(0xFF00, 0xFFF0)]),
    "NotoSansArabic": ("notosansarabic/NotoSansArabic%5Bwdth,wght%5D.ttf",
                       # pdf shapes Arabic itself, into the presentation forms.
                       [ASCII, PUNCTUATION, range(0x0600, 0x0700), range(0x0750, 0x0780),
                        range(0xFB50, 0xFE00), range(0xFE70, 0xFF00)],
                       []),
}
WEIGHTS = {"Regular": 400, "Bold": 700}


def site_characters():
    """Every character in the lessons, the path titles, the translations and
    the site's own copy."""
    files = [ROOT / "content" / "paths.json", ROOT / "tools" / "site_gen" / "lib" / "src" / "copy.dart"]
    files += sorted((ROOT / "content" / "lessons").rglob("lesson.json"))
    files += sorted((ROOT / "content" / "i18n").glob("*.json"))
    chars = set()
    for f in files:
        chars |= {ord(c) for c in f.read_text(encoding="utf-8")}
    return chars


def fetch(url):
    with urllib.request.urlopen(url, timeout=120) as r:
        return r.read()


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    used = site_characters()
    for family, (path, always, when_used) in FAMILIES.items():
        print(family, "downloading")
        variable = fetch(f"{GOOGLE_FONTS}/{path}")
        wanted = {c for r in always for c in r}
        wanted |= {c for c in used if any(c in r for r in when_used)}
        for style, weight in WEIGHTS.items():
            font = TTFont(io.BytesIO(variable))
            axes = {a.axisTag: a.defaultValue for a in font["fvar"].axes}
            axes["wght"] = weight
            if "wdth" in axes:
                axes["wdth"] = 100
            font = instancer.instantiateVariableFont(font, axes)
            options = subset.Options()
            options.hinting = False
            options.desubroutinize = True
            options.notdef_outline = True
            sub = subset.Subsetter(options)
            have = set(font.getBestCmap())
            sub.populate(unicodes=sorted(wanted & have))
            sub.subset(font)
            target = HERE / f"{family}-{style}.ttf"
            font.save(target)
            print(f"  {target.name}: {len(wanted & have)} characters, {target.stat().st_size // 1024} KB")
        (HERE / f"OFL-{family}.txt").write_bytes(fetch(f"{GOOGLE_FONTS}/{path.split('/')[0]}/OFL.txt"))


if __name__ == "__main__":
    main()
