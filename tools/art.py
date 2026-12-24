#!/usr/bin/env python3
"""Membuat assets/atlas.png (semua gambar game) dan shared/World/Atlas.luau (posisinya). Butuh Pillow."""
import os, random
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
T = 24
atlas = Image.new('RGBA', (512, 512))
entries = {}
cursor = [0, 0, 0]  # x, y, tinggi baris

def place(name, im):
    w, h = im.size
    if cursor[0] + w > 512:
        cursor[0], cursor[1], cursor[2] = 0, cursor[1] + cursor[2] + 2, 0
    assert cursor[1] + h <= 512, 'atlas penuh'
    atlas.paste(im, (cursor[0], cursor[1]))
    entries[name] = (cursor[0], cursor[1], w, h)
    cursor[0] += w + 2
    cursor[2] = max(cursor[2], h)

def new(w=T, h=T, fill=None):
    im = Image.new('RGBA', (w, h), fill or (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)

def speckle(d, n, colors, w=T, h=T):
    for _ in range(n):
        d.point((random.randrange(w), random.randrange(h)), fill=random.choice(colors))

def outline(im, color):
    w, h = im.size
    out = im.copy()
    a, o = im.load(), out.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] < 255 and any(0 <= x+i < w and 0 <= y+j < h and a[x+i, y+j][3] == 255 for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                o[x, y] = color
    return out

random.seed(8)
# ---------- tanah ----------
def grass(extra):
    im, d = new(fill=(112, 176, 76, 255))
    speckle(d, 40, [(98, 160, 68, 255), (126, 190, 84, 255)])
    for _ in range(3):
        x, y = random.randrange(2, T-3), random.randrange(3, T-2)
        d.line([x, y, x+1, y+2], fill=(80, 142, 60, 255)); d.line([x+3, y, x+2, y+2], fill=(80, 142, 60, 255))
    extra(d)
    return im
def flowers(d):
    for x, y, c in ((5, 6, (244, 120, 160)), (16, 10, (255, 255, 255)), (9, 18, (150, 130, 240))):
        for i, j in ((-2,0),(2,0),(0,-2),(0,2),(-1,0),(1,0),(0,-1),(0,1)): d.point((x+i, y+j), fill=c+(255,))
        d.point((x, y), fill=(250, 190, 40, 255))
def thick(d):
    for x in range(2, T-2, 4):
        y = random.randrange(4, T-5)
        for dx in (-1, 0, 1): d.line([x+dx*2, y, x, y+5], fill=(70, 132, 56, 255))
place('.', grass(lambda d: None))
place(';', grass(thick))
place('f', grass(flowers))

def bricks(base, tones, light, dark, h):
    im, d = new(fill=base)
    for row in range(T // h):
        x = -random.randint(2, 12)
        y = row * h
        while x < T:
            w = random.randint(11, 15)
            d.rounded_rectangle([x+1, y+1, x+w-1, y+h-1], 2, fill=random.choice(tones))
            d.line([x+3, y+1, x+w-3, y+1], fill=light); d.line([x+3, y+h-1, x+w-2, y+h-1], fill=dark)
            x += w
    speckle(d, 12, [dark, light])
    return im
place('p', bricks((229,196,122,255), [(232,200,126,255),(224,189,113,255),(238,208,136,255)], (247,222,156,255), (196,156,88,255), 8))
def dirt():
    im, d = new(fill=(204, 164, 104, 255))
    speckle(d, 60, [(184,144,88,255), (220,184,124,255)])
    for _ in range(3):
        x, y = random.randrange(T-5), random.randrange(T-4)
        d.ellipse([x, y, x+4, y+3], fill=(170,132,82,255)); d.line([x+1, y, x+3, y], fill=(232,200,142,255))
    return im
place(',', dirt())
def water():
    im, d = new(fill=(62, 140, 214, 255))
    speckle(d, 30, [(56,128,202,255), (78,154,224,255)])
    for x, y in ((3, 5), (13, 15), (6, 20)):
        d.line([x, y, x+6, y], fill=(164,212,244,255)); d.line([x+1, y+1, x+4, y+1], fill=(46,112,186,255))
    return im
place('~', water())

# ---------- rumah ----------
def roof(base, dark, light, top):
    im, d = new(fill=base)
    for row in range(4):
        y = row * 6
        off = 4 if row % 2 else 0
        for x in range(-8 + off, T, 8):
            d.rounded_rectangle([x, y-2, x+7, y+5], 3, fill=base, outline=dark)
            d.line([x+2, y+1, x+4, y+1], fill=light)
    if top:
        d.rectangle([0, 0, T, 4], fill=light); d.line([0, 4, T, 4], fill=dark); d.line([0, 0, T, 0], fill=dark)
    return im
for ch, args in (('A', ((204,70,60),(134,38,40),(240,128,108),True)), ('R', ((204,70,60),(134,38,40),(240,128,108),False)),
                 ('V', ((66,116,188),(34,62,112),(126,178,232),True)), ('B', ((66,116,188),(34,62,112),(126,178,232),False))):
    place(ch, roof(*[c+(255,) for c in args[:3]], args[3]))
def wall(kind):
    im, d = new(fill=(238, 218, 180, 255))
    speckle(d, 25, [(226,204,164,255), (246,230,198,255)])
    d.rectangle([0, 0, T, 2], fill=(126,86,56,255)); d.line([0, 3, T, 3], fill=(184,150,110,255))
    d.rectangle([0, T-5, T, T], fill=(150,150,166,255))
    for x in range(0, T, 8): d.line([x, T-4, x, T], fill=(108,108,126,255))
    d.line([0, T-5, T, T-5], fill=(196,196,210,255))
    d.rectangle([0, 3, 1, T-6], fill=(166,120,78,255))
    if kind == 'J':
        d.rectangle([4, 5, 19, 16], fill=(120,80,50,255)); d.rectangle([6, 7, 17, 14], fill=(140,210,244,255))
        d.line([11, 7, 11, 14], fill=(120,80,50,255), width=2); d.line([7, 8, 9, 8], fill=(255,255,255,255))
        d.rectangle([3, 17, 20, 18], fill=(176,124,76,255))
        for x, c in ((5,(244,120,160)), (9,(255,255,255)), (13,(244,120,160)), (17,(255,255,255))): d.rectangle([x, 15, x+1, 16], fill=c+(255,))
    if kind == 'D':
        d.rounded_rectangle([4, 4, 19, 24], 6, fill=(92,56,36,255)); d.rounded_rectangle([6, 6, 17, 24], 5, fill=(160,104,60,255))
        for x in (9, 13): d.line([x, 8, x, 22], fill=(128,80,48,255))
        d.rectangle([14, 15, 15, 16], fill=(250,210,90,255))
    return im
for ch in 'WJD': place(ch, wall(ch))

# ---------- objek (digambar di atas rumput) ----------
GREENS = [(30,88,48,255),(50,124,52,255),(84,164,58,255),(134,202,66,255),(194,234,100,255)]
def foliage(w, h, n, r):
    im, d = new(w, h)
    pts = []
    while len(pts) < n:
        x, y = random.uniform(r, w-r-1), random.uniform(r, h-r-1)
        if ((x-w/2)/(w/2-r/2))**2 + ((y-h/2)/(h/2-r/2))**2 <= 1: pts.append((x, y))
    d.ellipse([r, r, w-r-1, h-r-1], fill=GREENS[0])
    for x, y in sorted(pts, key=lambda p: p[1]):
        t = 1 - (y/h)*0.8 - (x/w)*0.2
        base = 1 if t < .38 else 2 if t < .68 else 3
        d.ellipse([x-r, y-r, x+r, y+r], fill=GREENS[base-1])
        d.ellipse([x-r+1, y-r, x+r-2, y+r-2], fill=GREENS[base])
        d.line([x-1, y-r+1, x+1, y-r+1], fill=GREENS[base+1])
    return outline(im, (24, 60, 40, 255))
def shadow(d, cx, cy, rx, ry):
    d.ellipse([cx-rx, cy-ry, cx+rx, cy+ry], fill=(40, 70, 30, 90))
def trunk(im, cx, by, w, h):
    t, d = new(*im.size)
    d.polygon([(cx-w//2, by-h), (cx+w//2, by-h), (cx+w//2, by-5), (cx+w, by), (cx+2, by-2), (cx-2, by), (cx-w, by-1), (cx-w//2, by-6)], fill=(146,94,52,255))
    d.line([cx-w//2+1, by-h, cx-w//2+1, by-5], fill=(190,132,76,255), width=2)
    d.line([cx+w//2-1, by-h, cx+w//2-1, by-5], fill=(100,60,40,255), width=2)
    im.alpha_composite(outline(t, (64,40,30,255)))
def tree():
    im, d = new(36, 48); shadow(d, 18, 43, 14, 4); trunk(im, 18, 46, 9, 20)
    im.alpha_composite(foliage(34, 32, 34, 5), (1, 0)); return im
def bush():
    im, d = new(T, T); shadow(d, 12, 20, 11, 3); im.alpha_composite(foliage(22, 18, 16, 4), (1, 4))
    d = ImageDraw.Draw(im)
    for x, y in ((7, 11), (15, 14), (13, 8)): d.rectangle([x, y, x+1, y+1], fill=(228,72,72,255))
    return im
def rock():
    im, d = new(T, T); shadow(d, 12, 19, 11, 3)
    r, q = new(T, T)
    q.polygon([(3,19),(4,11),(9,6),(16,7),(21,13),(20,19)], fill=(150,150,166,255))
    q.polygon([(4,11),(9,6),(16,7),(13,11),(8,12)], fill=(196,196,210,255))
    q.polygon([(13,11),(21,13),(20,19),(14,19)], fill=(112,112,132,255))
    im.alpha_composite(outline(r, (60,56,76,255))); return im
def fence():
    im, d = new(T, T)
    r, q = new(T, T)
    for y in (10, 16): q.rectangle([0, y, T, y+2], fill=(184,132,80,255))
    for x in (3, 15): q.polygon([(x,6),(x+2,3),(x+5,6),(x+5,21),(x,21)], fill=(160,108,64,255)); q.line([x+1,6,x+1,20], fill=(206,156,98,255))
    im.alpha_composite(outline(r, (74,48,34,255))); return im
def banner():
    im, d = new(20, 44); shadow(d, 10, 41, 8, 3)
    b, q = new(20, 44)
    q.rectangle([1, 4, 18, 6], fill=(226,176,60,255)); q.rectangle([9, 1, 10, 42], fill=(130,86,50,255))
    q.polygon([(3,7),(16,7),(16,35),(13,32),(9,37),(6,32),(3,35)], fill=(196,56,52,255))
    q.rectangle([3, 7, 5, 33], fill=(228,88,70,255)); q.rectangle([14, 7, 16, 33], fill=(142,34,44,255))
    q.line([3, 9, 16, 9], fill=(248,206,90,255)); q.line([3, 30, 16, 30], fill=(248,206,90,255))
    q.polygon([(9,14),(13,19),(9,25),(6,19)], fill=(248,206,90,255))
    im.alpha_composite(outline(b, (70,30,30,255))); return im
def bench():
    im, d = new(T, T); shadow(d, 12, 19, 11, 3)
    b, q = new(T, T)
    q.rectangle([2, 6, 21, 10], fill=(176,120,70,255)); q.rectangle([2, 12, 21, 16], fill=(202,148,90,255))
    for x in (4, 18): q.rectangle([x, 8, x+1, 20], fill=(110,72,46,255))
    im.alpha_composite(outline(b, (70,44,32,255))); return im
def table():
    im, d = new(T, T); shadow(d, 12, 20, 11, 3)
    b, q = new(T, T)
    q.rectangle([10, 13, 13, 20], fill=(110,72,46,255)); q.ellipse([2, 6, 21, 16], fill=(190,134,80,255)); q.ellipse([4, 7, 19, 13], fill=(214,162,102,255))
    q.rectangle([7, 6, 10, 10], fill=(230,230,238,255)); q.rectangle([14, 8, 17, 11], fill=(232,190,70,255))
    im.alpha_composite(outline(b, (70,44,32,255))); return im
def campfire():
    im, d = new(T, T); shadow(d, 12, 19, 11, 4)
    for x, y in ((3,16),(7,19),(13,20),(18,17),(17,13),(4,13)): d.ellipse([x, y, x+4, y+3], fill=(150,150,166,255), outline=(70,66,86,255))
    d.line([6,18,18,13], fill=(130,82,48,255), width=3); d.line([6,13,18,18], fill=(100,62,40,255), width=3)
    d.polygon([(12,2),(17,10),(16,15),(12,17),(8,15),(7,10),(10,11)], fill=(240,110,40,255))
    d.polygon([(12,7),(15,12),(12,16),(9,13)], fill=(255,206,70,255)); d.line([12,12,12,14], fill=(255,248,200,255))
    return im
def sign():
    im, d = new(T, 32); shadow(d, 12, 29, 10, 3)
    b, q = new(T, 32)
    for x in (5, 17): q.rectangle([x, 8, x+1, 29], fill=(110,72,46,255))
    q.polygon([(1,7),(12,1),(22,7)], fill=(196,56,52,255)); q.rectangle([3, 9, 20, 22], fill=(190,134,80,255))
    for x, y, c in ((5,11,(250,244,220)), (12,12,(236,226,196)), (8,17,(250,244,220))): q.rectangle([x, y, x+5, y+4], fill=c+(255,)); q.point((x+2,y), fill=(196,56,52,255))
    im.alpha_composite(outline(b, (70,44,32,255))); return im
def great_tree():
    im, d = new(128, 128); shadow(d, 64, 116, 50, 11)
    trunk(im, 64, 122, 30, 62)
    d = ImageDraw.Draw(im)
    for x0, x1 in ((50, 34), (78, 96)): d.line([x0, 112, x1, 122], fill=(128,80,46,255), width=5)
    for x, y in ((58, 78), (66, 92), (70, 74)): d.line([x, y, x+2, y+14], fill=(100,60,40,255), width=2)
    im.alpha_composite(foliage(124, 86, 150, 10), (2, 0))
    d = ImageDraw.Draw(im)
    for x, y in ((24,44),(48,66),(84,62),(100,40),(64,24),(36,22)):
        d.line([x, y-5, x, y], fill=(90,60,40,255)); d.rectangle([x-2, y, x+2, y+6], fill=(255,214,90,255), outline=(120,76,30,255))
    return im
for name, fn in (('T', tree), ('b', bush), ('o', rock), ('F', fence), ('P', banner), ('h', bench), ('m', table), ('k', campfire), ('n', sign), ('G', great_tree)):
    place(name, fn())

# ---------- air mancur cadangan tidak dipakai; karakter ----------
S1, S2 = (255,220,184,255), (232,166,134,255)
H1, H2, H3 = (150,96,200,255), (96,58,148,255), (206,164,244,255)
C1, C2, C3 = (60,132,184,255), (36,88,136,255), (104,180,214,255)
CAPE, CAPE2 = (188,56,68,255), (134,34,54,255)
O = (52,30,40,255)
def chibi(view, frame):
    im, d = new(32, 40); shadow(d, 16, 37, 10, 3)
    s, d = new(32, 40)
    lift = {'idle': (0, 0), 'stepA': (2, 0), 'stepB': (0, 2)}[frame]
    def leg(x, up):
        d.rectangle([x, 31, x+3, 34-up], fill=(92,70,100,255)); d.rectangle([x-1, 34-up, x+4, 36-up], fill=(150,96,58,255)); d.line([x, 34-up, x+2, 34-up], fill=(202,142,88,255))
    if view == 'left':
        spread = {'idle': (12, 16), 'stepA': (9, 19), 'stepB': (14, 14)}[frame]
        d.polygon([(18,23),(25,31),(19,33)], fill=CAPE)
        leg(spread[0], lift[0]//2); leg(spread[1], lift[1]//2)
        d.polygon([(12,23),(20,23),(22,32),(10,32)], fill=C1); d.polygon([(18,23),(20,23),(22,32),(18,32)], fill=C2)
        d.rectangle([11,28,21,29], fill=(122,74,46,255))
        d.ellipse([13,23,18,29], fill=C3); d.rectangle([14,28,16,30], fill=S1)
        d.ellipse([6,7,23,24], fill=S1)
        d.pieslice([4,1,27,23], 180, 360, fill=H1); d.ellipse([15,6,28,24], fill=H1); d.polygon([(17,18),(27,16),(23,28)], fill=H2)
        for tri in ([(4,11),(11,11),(6,18)], [(9,11),(16,11),(14,15)]): d.polygon(tri, fill=H1)
        d.polygon([(12,3),(20,0),(17,5)], fill=H1); d.arc([7,3,22,17], 195, 265, fill=H3, width=2)
        d.rectangle([8,15,10,19], fill=O); d.rectangle([8,17,9,19], fill=(70,150,190,255)); d.point((9,16), fill=(255,255,255,255))
        d.line([8,21,10,21], fill=(246,140,130,255))
    else:
        leg(11, lift[0]); leg(17, lift[1])
        d.polygon([(11,23),(20,23),(23,32),(8,32)], fill=C1); d.polygon([(18,24),(20,23),(23,32),(18,32)], fill=C2)
        d.rectangle([10,28,21,29], fill=(122,74,46,255))
        for x, col in ((7, C3), (21, C2)):
            d.ellipse([x,23,x+4,29], fill=col); d.rectangle([x+1,28,x+3,30], fill=S1)
        if view == 'down':
            d.rectangle([14,27,17,30], fill=(250,206,80,255)); d.polygon([(12,23),(19,23),(15,26)], fill=(250,240,210,255))
            d.ellipse([7,7,24,24], fill=S1); d.arc([7,7,24,24], 40, 140, fill=S2)
            d.pieslice([5,1,26,22], 180, 360, fill=H1)
            d.polygon([(5,11),(8,11),(6,27),(4,22)], fill=H2); d.polygon([(26,11),(23,11),(25,27),(27,22)], fill=H2)
            for tri in ([(5,11),(12,11),(7,19)], [(10,11),(17,11),(12,15)], [(15,11),(21,11),(19,16)], [(20,11),(26,11),(24,19)]): d.polygon(tri, fill=H1)
            for x in (10, 18):
                d.rectangle([x,15,x+3,19], fill=O); d.rectangle([x+1,17,x+2,19], fill=(70,150,190,255)); d.point((x+1,16), fill=(255,255,255,255)); d.point((x+2,19), fill=(150,226,240,255))
            d.line([9,21,10,21], fill=(246,140,130,255)); d.line([21,21,22,21], fill=(246,140,130,255)); d.line([15,22,16,22], fill=(160,70,70,255))
        else:
            d.polygon([(10,23),(21,23),(24,33),(7,33)], fill=CAPE); d.polygon([(17,24),(21,23),(24,33),(17,33)], fill=CAPE2)
            d.ellipse([5,3,26,25], fill=H1); d.polygon([(5,14),(8,28),(15,24),(23,28),(26,14)], fill=H1)
            for x in (10, 15, 21): d.line([x,12,x-1,23], fill=H2)
        d.polygon([(13,3),(21,0),(18,5)], fill=H1); d.arc([8,3,23,17], 195, 265, fill=H3, width=2); d.line([18,4,22,7], fill=H3)
    im.alpha_composite(outline(s, O))
    return im
for direction, view in ((1,'down'), (2,'left'), (3,'right'), (4,'up')):
    for frame in ('idle', 'stepA', 'stepB'):
        im = chibi('left' if view == 'right' else view, frame)
        if view == 'right': im = im.transpose(Image.FLIP_LEFT_RIGHT)
        place(f'hero{direction}{frame}', im)

atlas.save(os.path.join(ROOT, 'assets', 'atlas.png'))
lines = ''.join(f'\t["{k}"] = {{ {v[0]}, {v[1]}, {v[2]}, {v[3]} }},\n' for k, v in entries.items())
open(os.path.join(ROOT, 'src/shared/World/Atlas.luau'), 'w').write(
    '--!strict\n-- DIBUAT OTOMATIS oleh tools/art.py. Isi: nama = { x, y, lebar, tinggi } di assets/atlas.png.\n'
    f'local rects: {{ [string]: {{ number }} }} = {{\n{lines}}}\n\nreturn rects\n')
