#!/usr/bin/env python3
"""Use Arc's light palette so Finder's native black icon labels stay readable."""
import sys
from PIL import Image, ImageDraw, ImageFont

WIDTH, HEIGHT, S = 660, 420, 2
img = Image.new('RGB', (WIDTH * S, HEIGHT * S), '#F7F9FF')
draw = ImageDraw.Draw(img)
font_dir = '/System/Library/Fonts/Supplemental/'

def text(y, message, size, color, bold=False):
    font = ImageFont.truetype(font_dir + ('Arial Bold.ttf' if bold else 'Arial.ttf'), size * S)
    draw.text((WIDTH * S / 2, y * S), message, font=font, fill=color, anchor='mt')

def line(points, color, width=1):
    draw.line([(x * S, y * S) for x, y in points], fill=color, width=width * S, joint='curve')

text(44, 'Nois for Mac.', 38, '#10141D', True)
text(97, 'Drag Nois to Applications.', 17, '#676A71')
line([(78, 143), (582, 143)], '#D4D6DB')
line([(306, 235), (354, 235)], '#0047FF', 2)
line([(346, 227), (354, 235), (346, 243)], '#0047FF', 2)
# Finder renders the actual app/folder icons and labels above this background.
img.save(sys.argv[1])
