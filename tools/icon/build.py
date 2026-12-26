"""Draws the app icon (a mihrab holding an open mushaf) and writes every size
the Android, iPhone and web apps need.

    pip install cairosvg pillow
    python tools/icon/build.py

Change the shapes or colours here, run it again, and commit what it writes.
"""
import io
import json
import pathlib

import cairosvg
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[2]
RES = ROOT / 'android/app/src/main/res'
IOS = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
WEB = ROOT / 'web'

BLUE, WHITE, GOLD = '#4D68BE', '#FFFFFF', '#D9A520'

# On a 512 x 512 canvas.
ARCH = 'M118 406V256A198 198 0 0 1 256 67.3A198 198 0 0 1 394 256V406Q394 422 378 422H134Q118 422 118 406Z'
PAGES = ('M251 372C229 354 195 348 152 354V278C194 272 229 280 251 298Z'
         'M261 372C283 354 317 348 360 354V278C318 272 283 280 261 298Z')
STAR = ('M256 168L267.1 179.1H282.9V194.9L294 206L282.9 217.1V232.9H267.1L256 244'
        'L244.9 232.9H229.1V217.1L218 206L229.1 194.9V179.1H244.9Z')

SHAPES = f'<path d="{ARCH}" fill="{WHITE}"/><path d="{PAGES}" fill="{BLUE}"/><path d="{STAR}" fill="{GOLD}"/>'


def svg(radius=0, scale=1.0):
    move = 256 * (1 - scale)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512">'
            f'<rect width="512" height="512" rx="{radius}" fill="{BLUE}"/>'
            f'<g transform="translate({move:g} {move:g}) scale({scale:g})">{SHAPES}</g></svg>')


def png(path, size, source, opaque=False):
    big = Image.open(io.BytesIO(cairosvg.svg2png(source.encode(), output_width=size * 4, output_height=size * 4)))
    image = big.convert('RGBA').resize((size, size), Image.LANCZOS)
    # The App Store refuses icons with an alpha channel.
    (image.convert('RGB') if opaque else image).save(path, optimize=True)


def vector(name, size, viewport, scale, move, paths):
    body = ''.join(f'''
        <path
            android:fillColor="{color}"
            android:fillType="evenOdd"
            android:pathData="{data}" />''' for data, color in paths)
    (RES / 'drawable' / f'{name}.xml').write_text(f'''<?xml version="1.0" encoding="utf-8"?>
<!-- Written by tools/icon/build.py -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="{size}dp"
    android:height="{size}dp"
    android:viewportWidth="{viewport}"
    android:viewportHeight="{viewport}">
    <group
        android:scaleX="{scale:g}"
        android:scaleY="{scale:g}"
        android:translateX="{move[0]:g}"
        android:translateY="{move[1]:g}">{body}
    </group>
</vector>
''')


def android():
    for folder, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
        png(RES / f'mipmap-{folder}' / 'ic_launcher.png', size, svg(radius=112))
    # Adaptive icon: phones show the middle 72 of 108 and cut it to their own shape.
    in_mask = 72 / 512
    outline = ARCH + PAGES + STAR
    vector('ic_launcher_foreground', 108, 108, in_mask, (18, 18), [(ARCH, WHITE), (PAGES, BLUE), (STAR, GOLD)])
    vector('ic_launcher_monochrome', 108, 108, in_mask, (18, 18), [(outline, WHITE)])
    # The status bar only draws the outline, so it needs a shape with holes.
    vector('ic_notification', 24, 24, 22 / 356, (12 - 256 * 22 / 356, 12 - 244.6 * 22 / 356), [(outline, WHITE)])


def ios():
    for image in json.loads((IOS / 'Contents.json').read_text())['images']:
        size = round(float(image['size'].split('x')[0]) * int(image['scale'][0]))
        png(IOS / image['filename'], size, svg(), opaque=True)


def web():
    png(WEB / 'favicon.png', 64, svg(radius=112))
    png(WEB / 'icons/apple-touch-icon.png', 180, svg(), opaque=True)
    for size in (192, 512):
        png(WEB / f'icons/Icon-{size}.png', size, svg(radius=112))
        # Maskable icons keep everything inside the middle 80%.
        png(WEB / f'icons/Icon-maskable-{size}.png', size, svg(scale=0.9), opaque=True)


if __name__ == '__main__':
    android()
    ios()
    web()
