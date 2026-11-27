#!/usr/bin/env python3
"""Build the site's social card with the actual Nois icon and Arc palette."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT = '/System/Library/Fonts/Supplemental/Arial'


def font(size, bold=False):
    return ImageFont.truetype(FONT + (' Bold.ttf' if bold else '.ttf'), size)


canvas = Image.new('RGB', (1200, 630), '#0B0B0B')
pen = ImageDraw.Draw(canvas)
with Image.open(ROOT / 'dist/Nois.app/Contents/Resources/Nois.icns') as source:
    mark = source.convert('RGBA').resize((140, 140), Image.Resampling.LANCZOS)
canvas.paste(mark, (530, 96), mark)
pen.text((600, 292), 'Nois for Mac', fill='#FFFFFF', font=font(76, True), anchor='mt')
pen.text((600, 402), 'Brown noise for focus.', fill='#9F9F9F', font=font(34), anchor='mt')
pen.line((360, 480, 840, 480), fill='#333333', width=2)
pen.text((600, 518), 'nois.sigma-inc.work', fill='#9F9F9F', font=font(23), anchor='mt')
canvas.save(ROOT / 'site/social.png', optimize=True)
