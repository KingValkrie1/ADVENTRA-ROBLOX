#!/usr/bin/env python3
"""Menggambar ikon HUD 24x24 lalu menyimpannya sebagai data teks di client/UI/Icons.luau. Butuh Pillow."""
import math, os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N = 24
O = (46, 28, 36, 255)

def new():
    im = Image.new('RGBA', (N, N))
    return im, ImageDraw.Draw(im)

def outline(im):
    out = im.copy(); a, o = im.load(), out.load()
    for y in range(N):
        for x in range(N):
            if a[x, y][3] == 0 and any(0 <= x+i < N and 0 <= y+j < N and a[x+i, y+j][3] for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                o[x, y] = O
    return out

GOLD, GOLD2, GOLD3 = (255,206,66,255), (206,136,34,255), (255,240,160,255)
WOOD, WOOD2, WOOD3 = (170,108,60,255), (112,68,40,255), (212,150,88,255)
RED, RED2, RED3 = (220,64,58,255), (146,34,44,255), (250,128,100,255)
WHITE, GREY = (255,255,255,255), (188,198,218,255)

def event():
    im, d = new()
    d.rectangle([3,10,20,21], fill=RED); d.rectangle([14,10,20,21], fill=RED2); d.rectangle([2,7,21,11], fill=RED3); d.line([3,11,20,11], fill=RED2)
    d.rectangle([10,7,13,21], fill=GOLD); d.line([13,8,13,21], fill=GOLD2)
    d.ellipse([5,2,11,7], fill=GOLD); d.ellipse([12,2,18,7], fill=GOLD); d.point([(7,4),(8,4),(15,4),(16,4)], fill=GOLD2); d.line([6,3,8,3], fill=GOLD3)
    d.line([4,13,4,18], fill=RED3)
    return outline(im)
def shop():
    im, d = new()
    d.rectangle([4,10,19,21], fill=WOOD3); d.rectangle([4,18,19,21], fill=WOOD); d.rectangle([6,12,10,21], fill=WOOD2); d.rectangle([13,12,17,16], fill=(132,208,244,255)); d.line([13,12,15,12], fill=WHITE)
    for i, x in enumerate(range(2, 22, 4)):
        c, c2 = (RED, RED2) if i % 2 == 0 else (WHITE, GREY)
        d.polygon([(max(x, 4),3),(min(x+3, 19),3),(x+3,8),(x,8)], fill=c); d.ellipse([x,6,x+3,10], fill=c); d.line([x+1,10,x+2,10], fill=c2)
    d.line([4,3,19,3], fill=GOLD); d.point((9,17), fill=GOLD)
    return outline(im)
def mapicon():
    im, d = new()
    d.polygon([(2,6),(8,3),(8,19),(2,22)], fill=(248,226,166,255)); d.polygon([(8,3),(16,6),(16,22),(8,19)], fill=(226,196,132,255)); d.polygon([(16,6),(22,3),(22,19),(16,22)], fill=(248,226,166,255))
    d.polygon([(3,13),(7,9),(7,14),(3,18)], fill=(118,180,80,255)); d.ellipse([17,12,21,17], fill=(96,170,230,255))
    for p in ((8,15),(10,14),(12,12),(14,13)): d.point(p, fill=RED)
    d.ellipse([12,2,20,10], fill=RED); d.polygon([(13,8),(19,8),(16,14)], fill=RED); d.ellipse([14,4,18,8], fill=WHITE); d.line([13,4,14,3], fill=RED3)
    return outline(im)
def bag():
    im, d = new()
    d.arc([7,1,16,10], 180, 360, fill=WOOD2, width=2)
    d.rounded_rectangle([3,6,20,22], 6, fill=WOOD); d.rectangle([15,9,19,20], fill=WOOD2)
    d.rounded_rectangle([3,6,20,14], 5, fill=WOOD3); d.line([4,14,19,14], fill=WOOD2)
    d.rectangle([10,12,13,17], fill=GOLD); d.rectangle([11,14,12,15], fill=GOLD2); d.line([6,8,11,8], fill=(240,190,120,255))
    d.rectangle([6,17,17,20], fill=WOOD3); d.line([6,17,17,17], fill=WOOD2)
    return outline(im)
def menu():
    im, d = new()
    d.rounded_rectangle([3,2,20,22], 3, fill=(66,108,184,255)); d.rectangle([3,2,6,22], fill=(40,68,128,255))
    d.rectangle([7,19,20,21], fill=(250,244,222,255)); d.line([7,20,19,20], fill=GREY)
    d.polygon([(13,6),(17,10),(13,15),(9,10)], fill=GOLD); d.polygon([(13,8),(15,10),(13,12),(11,10)], fill=GOLD3); d.line([8,3,18,3], fill=(130,176,236,255))
    d.rectangle([14,19,16,23], fill=RED)
    return outline(im)
def chat():
    im, d = new()
    d.rounded_rectangle([2,3,21,17], 6, fill=WHITE); d.polygon([(7,16),(12,16),(6,21)], fill=WHITE); d.line([5,16,19,16], fill=GREY)
    for x in (6,11,16): d.rectangle([x,9,x+1,10], fill=(64,120,200,255))
    return outline(im)
def sword():
    im, d = new()
    d.polygon([(18,2),(21,2),(21,5),(10,17),(6,13)], fill=(214,226,244,255)); d.polygon([(21,3),(21,5),(10,17),(8,15)], fill=(140,160,196,255)); d.line([8,13,19,3], fill=WHITE)
    d.line([3,11,12,20], fill=GOLD, width=3); d.line([4,11,8,15], fill=GOLD3)
    d.line([6,17,3,20], fill=WOOD2, width=3); d.ellipse([1,19,5,23], fill=GOLD)
    return outline(im)
def hand():
    im, d = new()
    skin, skin2 = (255,218,182,255), (226,162,128,255)
    for x, y in ((6,5),(9,3),(12,3),(15,5)): d.rounded_rectangle([x,y,x+2,14], 1, fill=skin); d.line([x+2,y+2,x+2,12], fill=skin2)
    d.rounded_rectangle([6,11,17,19], 3, fill=skin); d.polygon([(6,13),(2,10),(3,9),(8,12)], fill=skin); d.rectangle([8,19,15,22], fill=(70,132,184,255)); d.line([8,19,15,19], fill=GOLD)
    return outline(im)

def disc(colors, paint):
    """Lukisan skill berbentuk lingkaran: latar bergradasi radial + motif."""
    im, d = new()
    dark, mid = colors
    for y in range(N):
        for x in range(N):
            r = math.hypot(x-11.5, y-11.5)
            if r <= 12:
                t = min(1, math.hypot(x-9, y-9)/15)
                im.putpixel((x, y), tuple(int(mid[i]*(1-t)+dark[i]*t) for i in range(3)) + (255,))
    paint(ImageDraw.Draw(im))
    return im
def fire(d):
    d.polygon([(13,2),(17,8),(19,6),(20,14),(17,20),(11,22),(6,19),(4,13),(7,8),(9,12)], fill=(246,112,36,255))
    d.polygon([(13,7),(16,12),(17,17),(13,21),(8,18),(8,14),(11,15)], fill=(255,190,50,255))
    d.polygon([(12,13),(15,17),(12,21),(10,18)], fill=(255,248,190,255)); d.point([(5,6),(19,3),(3,17)], fill=(255,220,100,255))
def ice(d):
    for pts, c in (([(12,2),(15,11),(12,20),(9,11)], (214,244,255,255)), ([(5,7),(10,12),(8,20),(4,14)], (150,214,250,255)), ([(19,6),(20,14),(15,20),(14,12)], (150,214,250,255))):
        d.polygon(pts, fill=c)
    d.line([12,3,12,19], fill=WHITE); d.line([9,11,12,20], fill=(92,160,226,255)); d.point([(4,4),(19,3),(20,19),(3,19)], fill=WHITE)
def bolt(d):
    d.polygon([(15,1),(6,13),(11,13),(8,22),(19,9),(13,9),(18,1)], fill=(255,220,70,255)); d.line([15,2,8,12], fill=(255,252,200,255))
    for a, b in (((3,6),(6,8)), ((19,15),(22,18)), ((4,18),(6,16))): d.line([a,b], fill=(226,190,255,255))

ICONS = {
    'event': event(), 'shop': shop(), 'map': mapicon(), 'bag': bag(), 'menu': menu(), 'chat': chat(), 'sword': sword(), 'hand': hand(),
    'fire': disc(((104,20,26),(214,70,40)), fire), 'ice': disc(((16,40,104),(56,126,214)), ice), 'bolt': disc(((46,18,86),(132,72,196)), bolt),
}
for name, (dx, dy) in (('up',(0,-1)), ('down',(0,1)), ('left',(-1,0)), ('right',(1,0))):
    im, d = new()
    tip = (11.5+dx*7, 11.5+dy*7); base = (11.5-dx*5, 11.5-dy*5)
    d.polygon([tip, (base[0]+dy*9, base[1]+dx*9), (base[0]-dy*9, base[1]-dx*9)], fill=(104,100,122,255))
    ICONS[name] = im

CHARS = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
palette, data = {}, {}
for name, im in ICONS.items():
    # Lukisan lingkaran dikurangi warnanya supaya jumlah objek di layar tetap kecil.
    if name in ('fire', 'ice', 'bolt'):
        q = im.convert('RGB').quantize(12, dither=Image.Dither.NONE).convert('RGBA'); q.putalpha(im.getchannel('A')); im = q
    rows = []
    for y in range(N):
        row = ''
        for x in range(N):
            c = im.getpixel((x, y))
            if c[3] == 0: row += '.'; continue
            key = c[:3]
            if key not in palette: palette[key] = CHARS[len(palette)]
            row += palette[key]
        rows.append(row)
    data[name] = rows

colors = ''.join(f'\t["{v}"] = {{ {k[0]}, {k[1]}, {k[2]} }},\n' for k, v in palette.items())
icons = ''.join('\t["%s"] = {\n%s\t},\n' % (n, ''.join(f'\t\t"{r}",\n' for r in rows)) for n, rows in data.items())
path = os.path.join(ROOT, 'src/client/UI/Icons.luau')
text = open(path).read()
head, rest = text[:text.index('local COLORS')], text[text.index('local Icons = {}'):]
rest = rest.replace('holder.Size = UDim2.fromOffset(12 * pixel, 12 * pixel)', 'holder.Size = UDim2.fromOffset(#DATA[name][1] * pixel, #DATA[name] * pixel)')
head = head.replace('-- Ikon piksel 12x12 buatan sendiri', '-- DATA DIBUAT OLEH tools/ui_art.py. Ikon piksel 24x24 buatan sendiri')
open(path, 'w').write(head + 'local COLORS: { [string]: { number } } = {\n' + colors + '}\n\nlocal DATA: { [string]: { string } } = {\n' + icons + '}\n\n' + rest)
print(len(palette), 'warna')
