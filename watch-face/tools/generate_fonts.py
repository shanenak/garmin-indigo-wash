#!/usr/bin/env python3

import os
from PIL import Image
import freetype

# Configuration
FONT_SIZE_TIME = 112
FONT_SIZE_DATE = 18
FONT_PATH_TIME = os.path.join(os.path.dirname(__file__), 'Roboto-Regular.ttf')
FONT_PATH_DATE = os.path.join(os.path.dirname(__file__), 'Roboto-Regular.ttf')
OUTPUT_DIR = os.path.join(os.path.dirname(__file__), '..', 'resources', 'fonts')

# Characters to generate
TIME_CHARS = '0123456789:'
DATE_CHARS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ 0123456789·°/,-'

# Supersample factor — higher = better detail preservation for thin strokes
SUPERSAMPLE = 3

def generate_font_atlas(font_path, font_size, chars, output_name, ss=SUPERSAMPLE, kern_adjust=0):
    # Load font at Nx for supersampling
    face = freetype.Face(font_path)
    face.set_pixel_sizes(0, font_size * ss)

    # --- Pass 1: measure all glyphs at Nx ---
    max_cell_w  = 0
    max_cell_h  = 0
    max_ascent  = 0
    char_metrics = {}

    for char in chars:
        face.load_char(char)
        g = face.glyph
        bm = g.bitmap
        max_cell_w = max(max_cell_w, bm.width)
        max_cell_h = max(max_cell_h, bm.rows)
        max_ascent = max(max_ascent, g.bitmap_top)
        char_metrics[char] = {
            'width':   bm.width,
            'height':  bm.rows,
            'advance': g.advance.x >> 6,
            'left':    g.bitmap_left,
            'top':     g.bitmap_top,
        }

    # Round cell dimensions up to multiple of ss so division is exact
    rem_w = max_cell_w % ss
    if rem_w != 0:
        max_cell_w += ss - rem_w
    rem_h = max_cell_h % ss
    if rem_h != 0:
        max_cell_h += ss - rem_h

    atlas_w = max_cell_w * len(chars)
    atlas_h = max_cell_h

    # Grayscale atlas
    atlas = Image.new('L', (atlas_w, atlas_h), 0)

    x_offset = 0
    for char in chars:
        face.load_char(char)
        bm = face.glyph.bitmap
        if bm.width > 0 and bm.rows > 0:
            char_gray = Image.frombytes('L', (bm.width, bm.rows), bytes(bm.buffer))
            atlas.paste(char_gray, (x_offset, 0))
        x_offset += max_cell_w

    # Downsample Nx → 1x with LANCZOS, then re-threshold
    out_w = atlas_w // ss
    out_h = atlas_h // ss
    atlas = atlas.resize((out_w, out_h), Image.LANCZOS)
    atlas.save(f'{OUTPUT_DIR}/{output_name}.png')

    # --- Write .fnt ---
    cell_w = max_cell_w // ss
    base   = max_ascent // ss
    line_h = out_h

    with open(f'{OUTPUT_DIR}/{output_name}.fnt', 'w') as f:
        f.write(
            f'info face="Roboto" size={font_size} bold=0 italic=0 charset="" '
            f'unicode=1 stretchH=100 smooth=1 aa=1 padding=0,0,0,0 spacing=1,1 outline=0\n'
        )
        f.write(
            f'common lineHeight={line_h} base={base} '
            f'scaleW={out_w} scaleH={out_h} pages=1 packed=0 '
            f'alphaChnl=1 redChnl=0 greenChnl=0 blueChnl=0\n'
        )
        f.write(f'page id=0 file="{output_name}.png"\n')
        f.write(f'chars count={len(chars)}\n')

        for i, char in enumerate(chars):
            m = char_metrics[char]
            x_in_atlas = i * cell_w
            yoffset = base - (m['top'] // ss)
            f.write(
                f'char id={ord(char)}'
                f'   x={x_in_atlas}'
                f'   y=0'
                f'   width={m["width"] // ss}'
                f'   height={m["height"] // ss}'
                f'   xoffset={m["left"] // ss}'
                f'   yoffset={yoffset}'
                f'   xadvance={m["advance"] // ss + kern_adjust}'
                f'   page=0'
                f'   chnl=15\n'
            )

if __name__ == '__main__':
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    generate_font_atlas(FONT_PATH_TIME, FONT_SIZE_TIME, TIME_CHARS, 'TimeFont', kern_adjust=-4)
    # DateFont uses 2x supersample — simpler glyphs don't need 3x
    generate_font_atlas(FONT_PATH_DATE, FONT_SIZE_DATE, DATE_CHARS, 'DateFont', ss=2)
    print("Fonts generated successfully!")
