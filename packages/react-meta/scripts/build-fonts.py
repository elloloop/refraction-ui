#!/usr/bin/env python3
"""Writes the two fonts that Refraction UI ships, for the web and for Flutter, from one official release each.

    uv run --no-project --with fonttools==4.60.1 --with brotli==1.1.0 python -I packages/react-meta/scripts/build-fonts.py [downloads]

Both sides get the same glyphs because both are cut from the same file. The releases are downloaded into
`downloads` (a folder of the system's temporary files by default) and checked against their SHA-256.
"""
import hashlib
import io
import sys
import tempfile
import urllib.request
import zipfile
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = Path(__file__).resolve().parents[3]
WEB = ROOT / 'packages/react-meta/src/fonts'
FLUTTER = ROOT / 'packages/flutter/assets/fonts'

RELEASES = {
    'inter': (
        'https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip',
        '9883fdd4a49d4fb66bd8177ba6625ef9a64aa45899767dde3d36aa425756b11e',
        'LICENSE.txt',
    ),
    'jetbrains-mono': (
        'https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip',
        '6f6376c6ed2960ea8a963cd7387ec9d76e3f629125bc33d1fdcd7eb7012f7bbf',
        'OFL.txt',
    ),
}

# The lightest and heaviest weight that a theme or a component asks for.
WEIGHTS = (300, 700)
# Inter's optical size for text. A browser would move along this axis with the font size and Flutter would not.
TEXT_SIZE = 14

# The subsets of the web, by script: a browser downloads one only for a page that shows a letter of it.
SUBSETS = {
    'latin': 'U+0000-00FF,U+0131,U+0152-0153,U+02BB-02BC,U+02C6,U+02DA,U+02DC,U+0304,U+0308,U+0329,U+2000-206F,'
    'U+20AC,U+2122,U+2191,U+2193,U+2212,U+2215,U+FEFF,U+FFFD',
    'latin-ext': 'U+0100-02BA,U+02BD-02C5,U+02C7-02CC,U+02CE-02D7,U+02DD-02FF,U+1D00-1DBF,U+1E00-1E9F,'
    'U+1EF2-1EFF,U+2020,U+20A0-20AB,U+20AD-20C0,U+2113,U+2C60-2C7F,U+A720-A7FF',
    'vietnamese': 'U+0102-0103,U+0110-0111,U+0128-0129,U+0168-0169,U+01A0-01A1,U+01AF-01B0,U+0300-0301,'
    'U+0303-0304,U+0308-0309,U+0323,U+0329,U+1EA0-1EF9,U+20AB',
    'greek': 'U+0370-03FF',
    'greek-ext': 'U+1F00-1FFF',
    'cyrillic': 'U+0301,U+0400-045F,U+0490-0491,U+04B0-04B1,U+2116',
    'cyrillic-ext': 'U+0460-052F,U+1C80-1C8A,U+20B4,U+2DE0-2DFF,U+A640-A69F,U+FE2E-FE2F',
}

# Arrows, mathematics, keys, shapes and box drawing: what a line of English text or a terminal may show
# beyond its letters. What is left after it is in a last subset, `extra`.
SYMBOLS = 'U+2070-209F,U+2100-23FF,U+2500-27BF'
# Private codes are how Inter numbers its alternate glyphs, which the font's features reach anyway.
# Powerline's are the ones that text really holds, in a terminal.
PRIVATE = 'U+E000-F8FF'
POWERLINE = 'U+E0A0-E0B3'

FACES = [
    # family, style, release, file in the release, name of the Flutter file, ligatures
    ('Inter', 'normal', 'inter', 'InterVariable.ttf', 'Inter.ttf', True),
    ('Inter', 'italic', 'inter', 'InterVariable-Italic.ttf', 'Inter-Italic.ttf', True),
    # Code shows the characters that were typed, so its font has no ligatures.
    ('JetBrains Mono', 'normal', 'jetbrains-mono', 'fonts/variable/JetBrainsMono[wght].ttf', 'JetBrainsMono.ttf', False),
]


def release(name, folder):
    url, sha, licence = RELEASES[name]
    path = folder / url.rsplit('/', 1)[1]
    if not path.exists():
        with urllib.request.urlopen(url) as answer:
            path.write_bytes(answer.read())
    found = hashlib.sha256(path.read_bytes()).hexdigest()
    if found != sha:
        raise SystemExit(f'{path}: SHA-256 is {found}, expected {sha}')
    return zipfile.ZipFile(path), licence


def codepoints(ranges):
    found = set()
    for part in ranges.split(','):
        first, _, last = part[2:].partition('-')
        found.update(range(int(first, 16), int(last or first, 16) + 1))
    return found


def unicode_range(points):
    runs = []
    for point in sorted(points):
        if runs and runs[-1][1] == point - 1:
            runs[-1][1] = point
        else:
            runs.append([point, point])
    return ', '.join(f'U+{a:04X}' if a == b else f'U+{a:04X}-{b:04X}' for a, b in runs)


def cut(source, points, ligatures, flavor=None):
    font = TTFont(io.BytesIO(source), recalcTimestamp=False)
    options = subset.Options()
    options.layout_features = ['*']
    if not ligatures:
        features = {record.FeatureTag for record in font['GSUB'].table.FeatureList.FeatureRecord}
        options.layout_features = sorted(features - {'calt', 'clig', 'dlig', 'liga'})
    options.name_IDs = ['*']  # The licence and the copyright travel inside the file.
    options.hinting = False
    options.notdef_outline = True
    options.flavor = flavor
    cutter = subset.Subsetter(options)
    cutter.populate(unicodes=points)
    cutter.subset(font)
    out = io.BytesIO()
    font.flavor = flavor
    font.save(out)
    return out.getvalue()


def pinned(source):
    font = TTFont(io.BytesIO(source), recalcTimestamp=False)
    axes = {'wght': (WEIGHTS[0], 400, WEIGHTS[1])}
    if any(axis.axisTag == 'opsz' for axis in font['fvar'].axes):
        axes['opsz'] = TEXT_SIZE
    out = io.BytesIO()
    instancer.instantiateVariableFont(font, axes).save(out)
    return out.getvalue()


def main():
    downloads = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(tempfile.gettempdir()) / 'refraction-fonts'
    downloads.mkdir(parents=True, exist_ok=True)
    WEB.mkdir(parents=True, exist_ok=True)
    FLUTTER.mkdir(parents=True, exist_ok=True)
    releases = {name: release(name, downloads) for name in RELEASES}
    for name, (archive, licence) in releases.items():
        for folder in (WEB, FLUTTER):
            (folder / f'OFL-{name}.txt').write_bytes(archive.read(licence))
    rules = []
    for family, style, name, member, flutter_file, ligatures in FACES:
        source = pinned(releases[name][0].read(member))
        covered = set(TTFont(io.BytesIO(source)).getBestCmap()) - (codepoints(PRIVATE) - codepoints(POWERLINE))
        (FLUTTER / flutter_file).write_bytes(cut(source, covered, ligatures))
        parts = {key: covered & codepoints(ranges) for key, ranges in SUBSETS.items()}
        scripts = set().union(*parts.values())
        parts['symbols'] = covered & codepoints(SYMBOLS) - scripts
        parts['extra'] = covered - scripts - parts['symbols']
        for key, points in parts.items():
            if not points:
                continue
            file = '-'.join([name, key] + (['italic'] if style == 'italic' else [])) + '.woff2'
            (WEB / file).write_bytes(cut(source, points, ligatures, 'woff2'))
            rules.append(
                f"@font-face {{\n  font-family: '{family}';\n  font-style: {style};\n"
                f'  font-weight: {WEIGHTS[0]} {WEIGHTS[1]};\n  font-display: swap;\n'
                f"  src: url('./{file}') format('woff2');\n"
                f"  unicode-range: {SUBSETS[key].replace(',', ', ') if key in SUBSETS else unicode_range(points)};\n}}\n"
            )
    (WEB / 'fonts.css').write_text(
        '/* Written by scripts/build-fonts.py. Inter and JetBrains Mono (SIL Open Font License, the texts are\n'
        '   beside the files), from this package: a page downloads only the scripts it shows, and text is\n'
        '   drawn in a system font until they arrive. */\n' + ''.join(rules)
    )


if __name__ == '__main__':
    main()
