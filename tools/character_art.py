#!/usr/bin/env python3
"""Sprite karakter ADVENTRA (4 kelas, 4 arah, berlapis). Keluaran: assets/characters/. Butuh Pillow."""
import functools, json, os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'assets', 'characters')
CELL = 80                       # ukuran satu frame
BX, BY = 24, 15                 # posisi kotak karakter 32x48 di dalam frame
ANCHOR = (40, 62)               # titik kaki di dalam frame
INK = (44, 26, 38, 255)
DIRS = ('down', 'left', 'right', 'up')
ANIMS = (('idle', 4, 4), ('walk', 4, 8), ('run', 4, 11), ('attack', 4, 10), ('skill', 4, 8), ('hit', 2, 8), ('death', 4, 6))
SHEETS = (('move', ('idle', 'walk', 'run')), ('action', ('attack', 'skill')), ('react', ('hit', 'death')))
LAYERS = ('cape', 'body', 'clothing', 'armor', 'face', 'hair', 'accessory', 'offhand', 'weapon', 'effect')

def hexc(s): return tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def ramp(a, b, c): return (hexc(a), hexc(b), hexc(c))       # terang, dasar, gelap
SKIN = ramp('ffe8d0', 'fbcfa6', 'd8946f')
STEEL = ramp('e8f1f8', '9fb4c9', '5c6f8c')
GOLD = ramp('fff0a0', 'f2bc3c', 'b0701f')
LEATHER = ramp('c98f58', '96603a', '5f3b2a')
WOOD = ramp('b98052', '855436', '55332a')

CLASSES = {
    'warrior': dict(name='Warrior', hair=ramp('c88a4e', '945a34', '5e3526'), eye=hexc('2f6fc0'),
        cloth=ramp('6fa0dc', '3d6cb4', '27437a'), armor=STEEL, trim=GOLD, cape=ramp('ee6a58', 'c23a3c', '7f2234'),
        fx=ramp('fff7c8', 'ffd25a', 'f08a30')),
    'ranger': dict(name='Ranger', hair=ramp('fff0a8', 'ecc356', 'ad7e30'), eye=hexc('2f8a52'),
        cloth=ramp('84c45e', '4f9444', '2f6236'), armor=LEATHER, trim=ramp('f4ead0', 'd8c49a', 'a2895e'), cape=ramp('6c9a4c', '44703a', '2a4a30'),
        fx=ramp('efffd8', 'a8ec66', '4fb048')),
    'mage': dict(name='Mage', hair=ramp('fbf6ff', 'cfc2ee', '8e7cbc'), eye=hexc('8a3fd0'),
        cloth=ramp('8d76d8', '5b45ac', '38286f'), armor=ramp('5cc8d8', '2f8fb0', '1f5c80'), trim=GOLD, cape=ramp('6c58c0', '453290', '2a1e60'),
        fx=ramp('f0ffff', '7fe8ff', '3f9cf0')),
    'breaker': dict(name='Breaker', hair=ramp('ff9c58', 'dc5a2c', '93301f'), eye=hexc('c0392b'),
        cloth=ramp('6a5a68', '453845', '2a202e'), armor=ramp('a8a4b8', '6c657c', '413a50'), trim=ramp('ee6a50', 'b4332e', '6f1c28'), cape=ramp('6e2630', '4c1824', '2f0f1a'),
        fx=ramp('fff0d8', 'ff8a3c', 'd03a28')),
}

def blank(): return Image.new('RGBA', (CELL, CELL))

class P:
    """Kanvas satu lapisan. Koordinat relatif terhadap kotak karakter 32x48."""
    def __init__(self):
        self.im = blank(); self.d = ImageDraw.Draw(self.im)
    def pt(self, x, y): return (x + BX, y + BY)
    def shape(self, fn, col):
        """Bentuk berwarna dengan bayangan otomatis: cahaya dari kiri atas."""
        m = Image.new('1', (CELL, CELL)); fn(ImageDraw.Draw(m)); a = m.load()
        o = self.im.load()
        def on(x, y): return 0 <= x < CELL and 0 <= y < CELL and a[x, y]
        box = m.getbbox() or (0, 0, 0, 0)
        for y in range(box[1], box[3]):
            for x in range(box[0], box[2]):
                if not a[x, y]: continue
                if not on(x+1, y) or not on(x, y+1) or not on(x+2, y): c = col[2]
                elif not on(x-1, y) or not on(x, y-1): c = col[0]
                else: c = col[1]
                o[x, y] = c
    def rect(self, x0, y0, x1, y1, col): self.shape(lambda d: d.rectangle([self.pt(x0, y0), self.pt(x1, y1)], fill=1), col)
    def oval(self, x0, y0, x1, y1, col): self.shape(lambda d: d.ellipse([self.pt(x0, y0), self.pt(x1, y1)], fill=1), col)
    def poly(self, pts, col): self.shape(lambda d: d.polygon([self.pt(*p) for p in pts], fill=1), col)
    def line(self, pts, c, w=1): self.d.line([self.pt(*p) for p in pts], fill=c, width=w)
    def dot(self, x, y, c): self.d.point(self.pt(x, y), fill=c)
    def fill(self, x0, y0, x1, y1, c): self.d.rectangle([self.pt(x0, y0), self.pt(x1, y1)], fill=c)

def outline(im):
    out = im.copy(); a, o = im.load(), out.load()
    box = im.getbbox() or (1, 1, 0, 0)
    for y in range(max(box[1]-1, 0), min(box[3]+1, CELL)):
        for x in range(max(box[0]-1, 0), min(box[2]+1, CELL)):
            if a[x, y][3] == 0 and any(0 <= x+i < CELL and 0 <= y+j < CELL and a[x+i, y+j][3] == 255 for i, j in ((1,0),(-1,0),(0,1),(0,-1))):
                o[x, y] = INK
    return out

# ---------- pose ----------
def pose(anim, f, view):
    """dy/dx: geser badan atas. legs: (angkat kiri, angkat kanan, lebar). arm: fase senjata."""
    p = dict(dx=0, dy=0, lift=(0, 0), stride=0, arm='rest', sway=0)
    fwd = {'down': (0, 1), 'up': (0, -1), 'left': (-1, 0), 'right': (-1, 0)}[view]   # right = cermin left
    if anim == 'idle': p['dy'] = (0, 0, 1, 1)[f]; p['sway'] = (0, 0, 1, 0)[f]
    elif anim in ('walk', 'run'):
        big = anim == 'run'
        p['dy'] = ((-1, 0) if big else (0, 0))[f % 2] + (0 if f % 2 else (0 if big else 1))
        h = 3 if big else 2
        p['lift'] = ((h, 0), (0, 0), (0, h), (0, 0))[f]
        p['stride'] = (1, 0, -1, 0)[f] * (4 if big else 3)
        p['sway'] = 2 if big else 1
        if big: p['dx'], p['dy'] = fwd[0]*2, p['dy'] + max(fwd[1], 0)
    elif anim == 'attack':
        p['arm'] = ('windup', 'swing', 'strike', 'recover')[f]
        k = (-1, 1, 2, 0)[f]; p['dx'], p['dy'] = fwd[0]*k, fwd[1]*k; p['stride'] = 2 if f in (1, 2) else 0
    elif anim == 'skill':
        p['arm'] = ('windup', 'raise', 'raise', 'strike')[f]; p['dy'] = (1, -1, -2, 1)[f]; p['sway'] = (0, 1, 2, 1)[f]
    elif anim == 'hit':
        p['dx'], p['dy'] = -fwd[0]*(3, 1)[f], -fwd[1]*(3, 1)[f] + (0, 1)[f]
    elif anim == 'death':
        p['dy'] = (1, 4, 6, 0)[f]; p['arm'] = 'drop' if f else 'rest'
    return p

# ---------- bagian badan ----------
def legs(c, v, p, col, boot):
    up0, up1 = p['lift']
    if v == 'left':
        s = p['stride']
        for x, up in ((13 - s, up0), (16 + s, up1)):
            c.rect(x, 36, x+3, 42-up, col); c.rect(x-2, 42-up, x+3, 45-up, boot)
    else:
        for x, up in ((11, up0), (17, up1)):
            c.rect(x, 36, x+3, 42-up, col); c.rect(x-1, 42-up, x+4, 45-up, boot); c.line([(x, 43-up), (x+3, 43-up)], boot[0])

def draw_body(c, k, v, p):
    legs(c, v, p, SKIN, ramp('fbcfa6', 'fbcfa6', 'd8946f'))
    x, y = p['dx'], p['dy']
    if v == 'left':
        c.rect(12+x, 26+y, 20+x, 36+min(y, 1), SKIN); c.oval(6+x, 5+y, 25+x, 27+y, SKIN)
    else:
        c.rect(10+x, 26+y, 21+x, 36+min(y, 1), SKIN); c.oval(6+x, 6+y, 25+x, 27+y, SKIN)
        if v == 'down': c.oval(4+x, 16+y, 8+x, 21+y, SKIN); c.oval(23+x, 16+y, 27+x, 21+y, SKIN)

REST = {
    'Warrior': {'down': (6, 34, -1, 1), 'up': (25, 34, 1, 1), 'left': (11, 35, -2, 1)},
    'Ranger':  {'down': (6, 33, -1, -2), 'up': (25, 33, 1, -2), 'left': (14, 33, -1, -2)},
    'Mage':    {'down': (4, 33, 0, -1), 'up': (27, 33, 0, -1), 'left': (5, 34, 0, -1)},
    'Breaker': {'down': (6, 35, -1, -1), 'up': (25, 35, 1, -1), 'left': (18, 34, 1, -1)},
}

def hands(v, p, key):
    """Posisi tangan (senjata, tangan lain) dan arah senjata dalam vektor satuan piksel."""
    x, y, a = p['dx'], p['dy'], p['arm']
    swing = p['stride'] // 2
    if v == 'down':
        main = dict(rest=((7, 33-swing), (-1, -2)), windup=((5, 24), (-1, -1)), swing=((6, 31), (-1, 0)),
                    strike=((12, 37), (1, 2)), recover=((8, 35), (-1, 1)), drop=((5, 38), (-2, 1)), raise_=((7, 21), (0, -1)))
        off = (24, 33+swing)
    elif v == 'up':
        main = dict(rest=((24, 33-swing), (1, -2)), windup=((26, 26), (1, -1)), swing=((25, 28), (1, 0)),
                    strike=((19, 24), (-1, -2)), recover=((24, 31), (1, -1)), drop=((26, 38), (2, 1)), raise_=((24, 21), (0, -1)))
        off = (7, 33+swing)
    else:
        main = dict(rest=((15+swing, 33), (-1, -2)), windup=((21, 25), (2, -1)), swing=((12, 26), (-1, -2)),
                    strike=((9, 33), (-2, 1)), recover=((13, 34), (-1, 1)), drop=((12, 39), (-2, 1)), raise_=((11, 22), (0, -1)))
        off = (19-swing, 33)
    pos, d = main['raise_' if a == 'raise' else a]
    if a == 'rest':   # senjata saat diam tidak boleh menutupi wajah
        hx, hy, ddx, ddy = REST[key][v]
        pos, d = (hx + (swing if v == 'left' else 0), hy - (swing if v == 'down' else -swing if v == 'up' else 0)), (ddx, ddy)
    return (pos[0]+x, pos[1]+y), d, (off[0]+x, off[1]+y)

def draw_clothing(c, k, v, p):
    cl, tr = k['cloth'], k['trim']
    key = k['name']
    legs(c, v, p, cl if key != 'Mage' else k['cape'], LEATHER if key != 'Breaker' else k['armor'])
    x, y = p['dx'], p['dy']; low = min(y, 1)
    hem = dict(Warrior=38, Ranger=39, Mage=43, Breaker=37)[key]
    flare = 2 + (2 if key == 'Mage' else 0)
    if v == 'left':
        c.poly([(12+x, 26+y), (20+x, 26+y), (22+x//2, hem+low), (10+x//2, hem+low)], cl)
        c.fill(11+x, 34+y, 21+x, 35+y, LEATHER[2]); c.line([(11+x//2, hem+low-1), (21+x//2, hem+low-1)], tr[1])
    else:
        c.poly([(10+x, 26+y), (21+x, 26+y), (21+flare+x//2, hem+low), (10-flare+x//2, hem+low)], cl)
        c.line([(11-flare+x//2, hem+low-1), (20+flare+x//2, hem+low-1)], tr[1])
        c.fill(10+x, 34+y, 21+x, 35+y, LEATHER[2])
        if v == 'down':
            c.fill(14+x, 34+y, 17+x, 35+y, GOLD[1]); c.dot(14+x, 34+y, GOLD[0])
            if key == 'Mage': c.line([(15+x, 27+y), (15+x, 33+y)], tr[1]); c.line([(16+x, 36+y), (16+x, hem+low-2)], tr[2])
            if key == 'Ranger': c.line([(12+x, 27+y), (18+x, 33+y)], LEATHER[1], 2)
    # lengan
    main, _, off = hands(v, p, k['name'])
    sh = {'down': ((10, 29), (21, 29)), 'up': ((21, 29), (10, 29)), 'left': ((15, 29), (17, 29))}[v]
    order = ((sh[0], main), (sh[1], off)) if v != 'left' else ((sh[0], main),)
    for (sx, sy), (hx, hy) in order:
        sx, sy = sx+x, sy+y
        c.shape(lambda d, a=(sx, sy), b=(hx, hy): d.line([c.pt(*a), c.pt(*b)], fill=1, width=4), cl)
        c.oval(hx-2, hy-2, hx+1, hy+1, SKIN if key in ('Mage', 'Ranger') else k['armor'])

def draw_armor(c, k, v, p):
    x, y = p['dx'], p['dy']; a, t, key = k['armor'], k['trim'], k['name']
    front = v == 'down'
    if key == 'Warrior':
        if v == 'left':
            c.rect(12+x, 27+y, 20+x, 33+y, a); c.oval(12+x, 25+y, 20+x, 31+y, a); c.line([(13+x, 30+y), (19+x, 30+y)], t[1])
        else:
            c.poly([(11+x, 27+y), (20+x, 27+y), (19+x, 33+y), (12+x, 33+y)], a)
            for sx in (6, 20): c.oval(sx+x, 25+y, sx+5+x, 31+y, a); c.line([(sx+1+x, 29+y), (sx+4+x, 29+y)], t[1])
            if front: c.poly([(15+x, 28+y), (17+x, 30+y), (15+x, 32+y), (13+x, 30+y)], t)
    elif key == 'Ranger':
        if v == 'left': c.rect(13+x, 28+y, 19+x, 33+y, a); c.oval(13+x, 25+y, 19+x, 30+y, a)
        else:
            c.oval(20+x, 25+y, 26+x, 30+y, a); c.poly([(11+x, 29+y), (20+x, 29+y), (19+x, 33+y), (12+x, 33+y)], a)
            if front:
                for yy in (30, 32): c.dot(15+x, yy+y, t[0]); c.dot(16+x, yy+y, t[0])
    elif key == 'Mage':
        if v == 'left': c.poly([(11+x, 26+y), (21+x, 26+y), (19+x, 30+y), (13+x, 30+y)], a)
        else:
            c.poly([(8+x, 26+y), (23+x, 26+y), (20+x, 30+y), (15+x, 32+y), (11+x, 30+y)], a)
            c.line([(9+x, 27+y), (11+x, 29+y), (15+x, 31+y), (20+x, 29+y), (22+x, 27+y)], t[1])
            if front: c.fill(15+x, 28+y, 16+x, 29+y, k['fx'][1]); c.dot(15+x, 28+y, k['fx'][0])
    else:
        def spike(px, py, dx): c.poly([(px, py), (px+dx*3, py-5), (px+dx*3, py+1)], STEEL)
        if v == 'left':
            c.rect(12+x, 27+y, 21+x, 34+y, a); spike(16+x, 27+y, 1); c.oval(11+x, 23+y, 21+x, 32+y, a); c.line([(12+x, 29+y), (20+x, 29+y)], t[1], 2)
        else:
            c.poly([(10+x, 27+y), (21+x, 27+y), (19+x, 34+y), (12+x, 34+y)], a)
            spike(7+x, 26+y, -1); spike(24+x, 26+y, 1)
            for sx in (3, 20): c.oval(sx+x, 23+y, sx+8+x, 32+y, a); c.line([(sx+1+x, 29+y), (sx+7+x, 29+y)], t[1], 2)
            if front: c.line([(12+x, 28+y), (19+x, 33+y)], t[1]); c.line([(19+x, 28+y), (12+x, 33+y)], t[1])

def draw_face(c, k, v, p, anim, f):
    if v == 'up': return
    x, y = p['dx'], p['dy']; eye, key = k['eye'], k['name']
    closed = anim == 'death' and f > 0
    hurt = anim == 'hit'
    xs = (10, 19) if v == 'down' else (8,)
    for i, ex in enumerate(xs):
        ex, ey = ex+x, 17+y
        if closed: c.line([(ex, ey+2), (ex+2, ey+2)], INK)
        elif hurt: c.line([(ex, ey), (ex+2, ey+2), (ex, ey+4)] if i == 0 else [(ex+2, ey), (ex, ey+2), (ex+2, ey+4)], INK)
        else:
            c.fill(ex, ey, ex+2, ey+4, INK); c.fill(ex, ey+2, ex+2, ey+3, eye)
            c.dot(ex, ey+1, (255, 255, 255, 255)); c.dot(ex+2, ey+3, tuple(min(255, n+70) for n in eye[:3]) + (255,))
        brow = key in ('Breaker', 'Warrior')
        if brow and not closed: c.line([(ex-1, ey-2+(i if v == 'down' else 1)), (ex+2, ey-2+(1-i if v == 'down' else 0))], k['hair'][2])
    blush = (246, 140, 128, 255)
    if v == 'down':
        c.line([(8+x, 23+y), (9+x, 23+y)], blush); c.line([(22+x, 23+y), (23+x, 23+y)], blush)
        if hurt or anim == 'attack': c.fill(15+x, 23+y, 16+x, 24+y, (150, 60, 70, 255))
        else: c.line([(15+x, 24+y), (16+x, 24+y)], SKIN[2])
        if key == 'Breaker': c.line([(21+x, 14+y), (23+x, 22+y)], (190, 90, 90, 255))
    else:
        c.line([(11+x, 23+y), (12+x, 23+y)], blush); c.line([(7+x, 24+y), (8+x, 24+y)], SKIN[2])

def draw_hair(c, k, v, p):
    h, key = k['hair'], k['name']; x, y, s = p['dx'], p['dy'], p['sway']
    def poly(pts): c.poly([(a+x, b+y) for a, b in pts], h)
    def oval(a, b, d, e): c.oval(a+x, b+y, d+x, e+y, h)
    long = key == 'Mage'
    spiky = key == 'Breaker'
    if v == 'down':
        if long:
            poly([(4, 13), (9, 13), (9, 31+s), (5, 34+s), (3, 28)]); poly([(22, 13), (27, 13), (28, 28), (26, 34-s), (22, 31-s)])
        oval(5, 3, 26, 17)
        poly([(4, 11), (9, 8), (8, 21), (5, 19)]); poly([(27, 11), (22, 8), (23, 21), (26, 19)])
        for tri in ([(7, 9), (15, 9), (9, 17)], [(12, 8), (20, 8), (15, 15)], [(18, 8), (25, 9), (22, 17)]): poly(tri)
        if spiky:
            for tri in ([(5, 9), (2, 1), (11, 5)], [(10, 5), (14, -3), (18, 5)], [(20, 5), (29, 0), (26, 10)], [(4, 12), (0, 9), (7, 7)]): poly(tri)
        if key == 'Warrior': poly([(10, 5), (19, -1), (18, 6)])
        c.line([(9+x, 6+y), (13+x, 5+y)], h[0], 1); c.line([(8+x, 8+y), (9+x, 7+y)], h[0])
    elif v == 'up':
        oval(5, 3, 26, 26)
        poly([(5, 14), (26, 14), (25, 24), (21, 28), (18, 24), (15, 29), (12, 24), (9, 28), (6, 23)])
        if long: poly([(5, 14), (26, 14), (28+s, 30), (23, 36), (19, 32), (15, 37), (11, 32), (8, 36), (3+s, 30)])
        if key == 'Ranger': poly([(12, 20), (20, 20), (21+s, 32), (17+s, 37), (13+s, 31)])
        if spiky:
            for tri in ([(5, 9), (2, 1), (11, 5)], [(10, 5), (15, -3), (19, 5)], [(20, 5), (29, 1), (26, 10)]): poly(tri)
        for a, b, d, e in ((10, 7, 14, 6), (11, 12, 11, 21), (19, 11, 20, 22)):
            c.line([(a+x, b+y), (d+x, e+y)], h[0] if b < 10 else h[2])
    else:
        oval(6, 3, 27, 16); oval(15, 6, 28, 24)
        poly([(5, 11), (12, 7), (6, 16)]); poly([(9, 8), (17, 8), (14, 15)])
        poly([(15, 14), (27, 14), (24, 26), (20, 23), (17, 26)])
        if long: poly([(17, 14), (28, 14), (29+s, 30), (25+s, 36), (21, 30), (17, 32)])
        if key == 'Ranger': poly([(24, 12), (29+s, 16), (30+s, 28), (26+s, 34), (25, 22)])
        if spiky:
            for tri in ([(8, 8), (6, 0), (15, 5)], [(14, 4), (21, -3), (22, 6)], [(22, 6), (31, 4), (27, 13)]): poly(tri)
        c.line([(10+x, 7+y), (15+x, 5+y)], h[0])

def draw_accessory(c, k, v, p):
    x, y, s = p['dx'], p['dy'], p['sway']; key = k['name']; t = k['trim']
    if key == 'Warrior':
        if v == 'left': c.rect(6+x, 11+y, 24+x, 12+y, GOLD)
        else: c.rect(5+x, 11+y, 26+x, 12+y, GOLD)
        if v == 'down': c.poly([(15+x, 8+y), (18+x, 11+y), (15+x, 14+y), (12+x, 11+y)], k['cape'])
    elif key == 'Ranger':
        cap = k['cloth']
        if v == 'left':
            c.poly([(3+x, 11+y), (11+x, 2+y), (22+x, 2+y), (28+x, 11+y)], cap); c.rect(5+x, 10+y, 27+x, 12+y, LEATHER)
            c.poly([(20+x, 8+y), (24+x, 0+y), (31+x, -3+y+s), (27+x, 4+y)], k['cape'] if False else ramp('ff9a70', 'e4553f', '9c2f34'))
        else:
            c.poly([(5+x, 11+y), (10+x, 2+y), (21+x, 1+y), (26+x, 11+y)], cap); c.rect(4+x, 10+y, 27+x, 12+y, LEATHER)
            fx = 22 if v == 'down' else 9; sg = 1 if v == 'down' else -1
            c.poly([(fx+x, 8+y), (fx+sg*3+x, 0+y), (fx+sg*9+x, -3+y+s), (fx+sg*5+x, 4+y)], ramp('ff9a70', 'e4553f', '9c2f34'))
        # tabung panah
        def quiver(qx):
            c.poly([(qx+x, 25+y), (qx+5+x, 24+y), (qx+7+x, 38+y), (qx+2+x, 39+y)], LEATHER)
            for i in (0, 2, 4): c.line([(qx+i+x, 20+y), (qx+i+1+x, 24+y)], t[0]); c.dot(qx+i+x, 20+y, hexc('e4553f'))
        if v == 'up': quiver(13)
        elif v == 'left': quiver(20)
    elif key == 'Mage':
        hat = k['cape']
        if v == 'left':
            c.poly([(9+x, 9+y), (16+x, -6+y), (26+x, -9+y+s), (21+x, -1+y), (24+x, 9+y)], hat); c.oval(1+x, 6+y, 30+x, 13+y, hat)
        else:
            c.poly([(8+x, 9+y), (14+x, -6+y), (24+x, -10+y+s), (20+x, -2+y), (23+x, 9+y)], hat); c.oval(1+x, 6+y, 30+x, 13+y, hat)
        c.line([(9+x, 7+y), (22+x, 7+y)], t[1], 2)
        if v == 'down': c.poly([(15+x, 4+y), (17+x, 7+y), (15+x, 10+y), (13+x, 7+y)], k['fx'])
    else:
        horn = ramp('fff2d6', 'd9c39a', '98785a')
        if v == 'left':
            c.poly([(16+x, 10+y), (9+x, 8+y), (5+x, 1+y), (13+x, 5+y), (19+x, 7+y)], horn); c.rect(8+x, 10+y, 26+x, 12+y, k['armor'])
        else:
            for sg, bx in ((-1, 7), (1, 24)):
                c.poly([(bx+x, 9+y), (bx+sg*6+x, 6+y), (bx+sg*7+x, -2+y), (bx+sg*3+x, 3+y), (bx+x, 4+y)], horn)
            c.rect(5+x, 10+y, 26+x, 12+y, k['armor'])
            if v == 'down': c.fill(14+x, 10+y, 17+x, 11+y, t[1]); c.dot(14+x, 10+y, t[0])

def draw_cape(c, k, v, p):
    key = k['name']
    if key == 'Ranger': col, end = k['cape'], 38
    elif key == 'Mage': col, end = k['cape'], 41
    elif key == 'Warrior': col, end = k['cape'], 42
    else: col, end = k['cape'], 40
    x, y, s = p['dx'], p['dy'], p['sway']
    flow = abs(p['stride']) + s
    if v == 'down': c.poly([(9+x, 26+y), (22+x, 26+y), (27+x//2+s, end), (21, end-2), (16, end), (10, end-2), (4+x//2-s, end)], col)
    elif v == 'up':
        c.poly([(9+x, 26+y), (22+x, 26+y), (25+x//2+s, end), (20+s, end-3), (16, end), (12-s, end-3), (6+x//2-s, end)], col)
        c.line([(12+x, 30+y), (11-s, end-4)], col[2]); c.line([(19+x, 30+y), (20+s, end-4)], col[2]); c.line([(10+x, 27+y), (21+x, 27+y)], k['trim'][1])
    else: c.poly([(17+x, 26+y), (21+x, 27+y), (26+flow, end-4-flow//2), (23+flow, end), (17, end-2)], col)

# ---------- senjata ----------
def seg(c, a, b, col, w):
    c.shape(lambda d: d.line([c.pt(*a), c.pt(*b)], fill=1, width=w), col)

def along(o, d, n, side=0):
    """Titik sejauh n piksel dari o searah d, bergeser 'side' piksel tegak lurus."""
    l = (d[0]**2 + d[1]**2) ** 0.5
    ux, uy = d[0]/l, d[1]/l
    return (round(o[0] + ux*n - uy*side), round(o[1] + uy*n + ux*side))

def draw_weapon(c, k, v, p, anim, f):
    key = k['name']
    hand, d, off = hands(v, p, k['name'])
    if anim == 'death' and f == 3: hand, d = (6, 46), (1, 0)   # senjata tergeletak di tanah
    if key == 'Warrior':
        seg(c, along(hand, d, -3), along(hand, d, 2), LEATHER, 2)
        c.poly([along(hand, d, 4, -2), along(hand, d, 15, -2), along(hand, d, 19), along(hand, d, 15, 2), along(hand, d, 4, 2)], STEEL)
        c.line([along(hand, d, 5), along(hand, d, 15)], STEEL[0])
        seg(c, along(hand, d, 3, -5), along(hand, d, 3, 5), GOLD, 2)
        c.fill(*along(hand, d, -4), along(hand, d, -4)[0]+1, along(hand, d, -4)[1]+1, GOLD[1])
    elif key == 'Ranger':
        # busur dipegang tegak lurus arah bidik
        aim = {'down': (0, 1), 'up': (0, -1), 'left': (-1, 0)}[v]
        if p['arm'] == 'rest': bow_o, aim = {'down': (hand[0]-2, hand[1]+1), 'up': (hand[0]+2, hand[1]+1), 'left': (hand[0]-4, hand[1]+3)}[v], {'down': (-1, 0), 'up': (1, 0), 'left': (-1, 0)}[v]
        elif p['arm'] == 'drop': bow_o, aim = ((15, 46) if f == 3 else hand), (0, -1)
        elif p['arm'] == 'raise': bow_o, aim = hand, (0, -1)
        else: bow_o = {'down': (15+p['dx'], 35+p['dy']), 'up': (15+p['dx'], 24+p['dy']), 'left': (9+p['dx'], 30+p['dy'])}[v]
        perp = (-aim[1], aim[0])
        pts = [along(along(bow_o, perp, s*11), aim, -4) for s in (-1, 1)]
        mid = [along(along(bow_o, perp, s*6), aim, 1) for s in (-1, 1)]
        for seq in ((pts[0], mid[0]), (mid[0], along(bow_o, aim, 2)), (along(bow_o, aim, 2), mid[1]), (mid[1], pts[1])): seg(c, *seq, WOOD, 3)
        for q in pts: c.fill(q[0], q[1], q[0]+1, q[1]+1, GOLD[1])
        pull = {'windup': 6, 'swing': 9}.get(p['arm'], 0)
        nock = along(bow_o, aim, -4-pull)
        c.line([pts[0], nock, pts[1]], (236, 236, 228, 255))
        if p['arm'] in ('windup', 'swing', 'strike'):
            start = nock if p['arm'] != 'strike' else along(bow_o, aim, 4)
            tip = along(start, aim, 13)
            c.line([start, tip], WOOD[0]); c.poly([along(tip, aim, 3), along(tip, aim, -1, -2), along(tip, aim, -1, 2)], STEEL)
    elif key == 'Mage':
        top = along(hand, d, 17)
        seg(c, along(hand, d, -9), along(hand, d, 14), WOOD, 3)
        for s in (-4, 4): seg(c, along(hand, d, 13), along(hand, d, 19, s), GOLD, 2)
        c.poly([along(top, d, 5), along(top, d, 0, -3), along(top, d, -3), along(top, d, 0, 3)], k['fx'])
        c.dot(*along(top, d, 1, -1), (255, 255, 255, 255))
    else:
        head = along(hand, d, 15)
        seg(c, along(hand, d, -6), head, LEATHER, 3)
        c.poly([along(head, d, -4, -7), along(head, d, 4, -7), along(head, d, 5, -5), along(head, d, 5, 5), along(head, d, 4, 7), along(head, d, -4, 7)], k['armor'])
        for s in (-4, 4): c.line([along(head, d, -3, s), along(head, d, 3, s)], k['trim'][1], 2)
        c.poly([along(head, d, 5, -2), along(head, d, 10), along(head, d, 5, 2)], STEEL)

def draw_offhand(c, k, v, p, anim, f):
    if k['name'] != 'Warrior': return
    _, _, off = hands(v, p, k['name'])
    ox, oy = off
    if anim == 'death' and f == 3: ox, oy = 27, 36
    if v == 'left':   # perisai dibawa di depan badan sisi kiri
        ox, oy = 12+p['dx'], 32+p['dy']
    if p['arm'] == 'drop': oy += 4
    w = 5 if v != 'up' else 4
    c.poly([(ox-w, oy-7), (ox+w, oy-7), (ox+w, oy+1), (ox, oy+8), (ox-w, oy+1)], STEEL)
    c.poly([(ox-w+2, oy-5), (ox+w-2, oy-5), (ox+w-2, oy), (ox, oy+5), (ox-w+2, oy)], k['cloth'])
    if v != 'up': c.line([(ox, oy-4), (ox, oy+3)], GOLD[1], 2); c.line([(ox-2, oy-2), (ox+2, oy-2)], GOLD[1])

def draw_effect(c, k, v, p, anim, f):
    fx = k['fx']; x, y = p['dx'], p['dy']
    hand, d, _ = hands(v, p, k['name'])
    fwd = {'down': (0, 1), 'up': (0, -1), 'left': (-1, 0)}[v]
    cx, cy = 15+x, 31+y
    if anim == 'attack' and f == 2:
        o = (cx + fwd[0]*13, cy + fwd[1]*13)
        if k['name'] == 'Mage':
            c.oval(o[0]+fwd[0]*3-5, o[1]+fwd[1]*3-5, o[0]+fwd[0]*3+5, o[1]+fwd[1]*3+5, fx)
        elif k['name'] != 'Ranger':
            side = (-fwd[1], fwd[0])
            arc = [(o[0]+side[0]*s-fwd[0]*(s*s//14), o[1]+side[1]*s-fwd[1]*(s*s//14)) for s in range(-12, 13, 3)]
            c.line(arc, fx[1], 3); c.line(arc[1:-1], fx[0], 1)
            if k['name'] == 'Breaker':
                for s in (-9, 9): c.fill(o[0]+side[0]*s-1, o[1]+side[1]*s+3, o[0]+side[0]*s+1, o[1]+side[1]*s+5, fx[2])
    if anim == 'skill' and f in (1, 2, 3):
        r = (0, 11, 15, 17)[f]
        box = [c.pt(15-r, 43-r//3), c.pt(16+r, 43+r//3)]
        c.d.ellipse(box, outline=fx[1], width=2)
        for i, (sx, sy) in enumerate(((-13, 30), (16, 26), (-9, 12), (14, 8), (-14, 44), (17, 40))):
            px, py = sx+15 - (2 if sx < 0 else -2)*(f-1), sy - f*3 + (i % 2)*2
            c.line([(px-2, py), (px+2, py)], fx[1]); c.line([(px, py-2), (px, py+2)], fx[1]); c.dot(px, py, fx[0])

# ---------- rakit frame ----------
ORDER = {
    'down': ('cape', 'body', 'clothing', 'armor', 'face', 'hair', 'accessory', 'offhand', 'weapon', 'effect'),
    'left': ('weapon_behind', 'body', 'clothing', 'armor', 'cape', 'face', 'hair', 'accessory', 'offhand', 'weapon', 'effect'),
    'up':   ('weapon', 'offhand', 'body', 'clothing', 'armor', 'cape', 'hair', 'accessory', 'effect'),
}

@functools.lru_cache(maxsize=None)
def layers_for(cls, view, anim, f):
    """Mengembalikan daftar (lapisan, gambar) urut belakang ke depan."""
    k = CLASSES[cls]; v = 'left' if view == 'right' else view; p = pose(anim, f, v)
    draw = dict(cape=lambda c: draw_cape(c, k, v, p), body=lambda c: draw_body(c, k, v, p),
        clothing=lambda c: draw_clothing(c, k, v, p), armor=lambda c: draw_armor(c, k, v, p),
        face=lambda c: draw_face(c, k, v, p, anim, f), hair=lambda c: draw_hair(c, k, v, p),
        accessory=lambda c: draw_accessory(c, k, v, p), offhand=lambda c: draw_offhand(c, k, v, p, anim, f),
        weapon=lambda c: draw_weapon(c, k, v, p, anim, f), effect=lambda c: draw_effect(c, k, v, p, anim, f))
    out = []
    for name in ORDER[v]:
        if name == 'weapon_behind': continue
        c = P(); draw[name](c)
        im = c.im
        if name not in ('face', 'effect'): im = outline(im)
        if anim == 'hit' and f == 0 and name != 'effect':
            white = Image.new('RGBA', im.size, (255, 255, 255, 255))
            mixed = Image.blend(im, white, 0.55); mixed.putalpha(im.getchannel('A')); im = mixed
        if anim == 'death' and f == 3 and name not in ('weapon', 'offhand'):      # rebah: putar 90 derajat (tanpa merusak piksel)
            rot = im.rotate(90 if v != 'up' else -90, resample=Image.NEAREST)
            im = blank(); box = rot.getbbox()
            if box: im.paste(rot, (0, 14))
        if view == 'right': im = im.transpose(Image.FLIP_LEFT_RIGHT)
        out.append((name, im))
    return out

def frame(cls, view, anim, f, only=None):
    im = blank()
    if only is None:
        s = ImageDraw.Draw(im)
        s.ellipse([ANCHOR[0]-11, ANCHOR[1]-4, ANCHOR[0]+11, ANCHOR[1]+2], fill=(20, 24, 40, 70))
    for name, layer in layers_for(cls, view, anim, f):
        if only is None or name == only: im.alpha_composite(layer)
    return im

# ---------- ekspor ----------
def sheet(cls, anims, only=None):
    counts = {a: n for a, n, _ in ANIMS}
    im = Image.new('RGBA', (CELL*sum(counts[a] for a in anims), CELL*len(DIRS)))
    for row, view in enumerate(DIRS):
        col = 0
        for a in anims:
            for f in range(counts[a]):
                im.alpha_composite(frame(cls, view, a, f, only), (col*CELL, row*CELL)); col += 1
    return im

def font(size, bold=True):
    try: return ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf' % ('-Bold' if bold else ''), size)
    except OSError: return ImageFont.load_default()

def big(im, n): return im.resize((im.width*n, im.height*n), Image.NEAREST)
BG, PANEL, FG, SUB = (26, 30, 48, 255), (40, 46, 70, 255), (240, 232, 208, 255), (160, 166, 190, 255)

def lineup():
    n = 7; W = 4*CELL*n
    im = Image.new('RGBA', (W, CELL*n+110), BG); d = ImageDraw.Draw(im)
    d.text((W//2, 34), 'ADVENTRA — Empat Kelas Awal', font=font(38), fill=FG, anchor='mm')
    for i, cls in enumerate(CLASSES):
        d.rounded_rectangle([i*CELL*n+10, 66, (i+1)*CELL*n-10, CELL*n+100], 16, fill=PANEL)
        im.alpha_composite(big(frame(cls, 'down', 'idle', 0), n), (i*CELL*n, 70))
        d.text((i*CELL*n+CELL*n//2, CELL*n+76), CLASSES[cls]['name'], font=font(28), fill=CLASSES[cls]['fx'][1], anchor='mm')
    return im

def turnaround():
    n = 5; S = CELL*n
    im = Image.new('RGBA', (170+S*4, 60+S*4), BG); d = ImageDraw.Draw(im)
    for i, t in enumerate(('Depan', 'Samping kiri', 'Samping kanan', 'Belakang')): d.text((170+i*S+S//2, 30), t, font=font(24), fill=FG, anchor='mm')
    for r, cls in enumerate(CLASSES):
        d.text((20, 60+r*S+S//2), CLASSES[cls]['name'], font=font(24), fill=CLASSES[cls]['fx'][1], anchor='lm')
        for i, view in enumerate(DIRS):
            d.rounded_rectangle([170+i*S+4, 60+r*S+4, 170+(i+1)*S-4, 60+(r+1)*S-4], 12, fill=PANEL)
            im.alpha_composite(big(frame(cls, view, 'idle', 0), n), (170+i*S, 60+r*S))
    return im

def anim_preview(view):
    n = 2; S = CELL*n
    im = Image.new('RGBA', (120+S*26+60, 40+S*4), BG); d = ImageDraw.Draw(im)
    for r, cls in enumerate(CLASSES):
        d.text((10, 40+r*S+S//2), CLASSES[cls]['name'], font=font(18), fill=CLASSES[cls]['fx'][1], anchor='lm')
        x = 120
        for a, count, _ in ANIMS:
            if r == 0: d.text((x+count*S//2, 20), a.upper(), font=font(18), fill=FG, anchor='mm')
            d.rounded_rectangle([x+2, 40+r*S+2, x+count*S-2, 40+(r+1)*S-2], 8, fill=PANEL)
            for f in range(count): im.alpha_composite(big(frame(cls, view, a, f), n), (x, 40+r*S)); x += S
            x += 10
    return im

def gif(path, view='down'):
    seq = [(a, f) for a, n, _ in ANIMS for f in range(n) for _ in range(1)]
    frames, durs = [], []
    n = 5; S = CELL*n
    for a, count, fps in ANIMS:
        reps = 3 if a in ('idle', 'walk', 'run') else 2
        for _ in range(reps):
            for f in range(count):
                im = Image.new('RGBA', (S*4, S+44), BG); d = ImageDraw.Draw(im)
                d.text((S*2, 22), a.upper(), font=font(24), fill=FG, anchor='mm')
                for i, cls in enumerate(CLASSES): im.alpha_composite(big(frame(cls, view, a, f), n), (i*S, 44))
                frames.append(im.convert('RGB')); durs.append(1000//fps + (500 if a == 'death' and f == count-1 else 0))
    frames[0].save(path, save_all=True, append_images=frames[1:], duration=durs, loop=0)

def palettes():
    names = ('hair', 'cloth', 'armor', 'trim', 'cape', 'fx')
    im = Image.new('RGBA', (170+6*180, 90+80*5), BG); d = ImageDraw.Draw(im)
    for i, t in enumerate(('Rambut', 'Pakaian', 'Armor', 'Hiasan', 'Jubah', 'Efek')): d.text((170+i*180+75, 30), t, font=font(20), fill=FG, anchor='mm')
    data = {'outline': '#%02x%02x%02x' % INK[:3], 'skin': ['#%02x%02x%02x' % c[:3] for c in SKIN]}
    rows = [(k['name'], [k[n] for n in names], k['fx'][1]) for k in CLASSES.values()]
    rows.append(('Bersama', [SKIN, STEEL, GOLD, LEATHER, WOOD, (INK, INK, INK)], FG))
    for r, (label, ramps, colr) in enumerate(rows):
        y = 60+r*80
        d.text((20, y+25), label, font=font(20), fill=colr, anchor='lm')
        for i, rp in enumerate(ramps):
            for j, c in enumerate(rp):
                d.rectangle([170+i*180+j*50, y, 170+i*180+j*50+48, y+48], fill=c)
                d.text((170+i*180+j*50+24, y+60), '%02x%02x%02x' % c[:3], font=font(10, False), fill=SUB, anchor='mm')
        if label != 'Bersama': data[label.lower()] = {n: ['#%02x%02x%02x' % c[:3] for c in CLASSES[label.lower()][n]] for n in names}
    d.text((170, 60+5*80+10), 'Baris Bersama: kulit, baja, emas, kulit samak, kayu, garis tepi', font=font(14, False), fill=SUB)
    return im, data

def main():
    os.makedirs(os.path.join(OUT, 'reference'), exist_ok=True)
    clipped = []
    for cls in CLASSES:
        base = os.path.join(OUT, cls); os.makedirs(os.path.join(base, 'layers'), exist_ok=True)
        for sname, anims in SHEETS:
            sheet(cls, anims).save(os.path.join(base, f'{cls}_{sname}.png'))
            for layer in LAYERS:
                im = sheet(cls, anims, layer)
                if im.getbbox(): im.save(os.path.join(base, 'layers', f'{cls}_{layer}_{sname}.png'))
        for view in DIRS:
            for a, n, _ in ANIMS:
                for f in range(n):
                    for name, im in layers_for(cls, view, a, f):
                        b = im.getbbox()
                        if b and (b[0] <= 0 or b[1] <= 0 or b[2] >= CELL or b[3] >= CELL): clipped.append((cls, view, a, f, name))
    ref = os.path.join(OUT, 'reference')
    lineup().save(os.path.join(ref, 'kelas.png'))
    turnaround().save(os.path.join(ref, 'arah.png'))
    anim_preview('down').save(os.path.join(ref, 'animasi_depan.png'))
    anim_preview('left').save(os.path.join(ref, 'animasi_samping.png'))
    gif(os.path.join(ref, 'animasi.gif'))
    im, data = palettes(); im.save(os.path.join(ref, 'palet.png'))
    with open(os.path.join(OUT, 'palette.json'), 'w') as fh: json.dump(data, fh, indent=1)
    with open(os.path.join(OUT, 'manifest.json'), 'w') as fh:
        json.dump(dict(cell=CELL, anchor=ANCHOR, directions=DIRS, layers=LAYERS, layerOrder=ORDER,
            animations={a: dict(frames=n, fps=fps) for a, n, fps in ANIMS}, sheets={s: list(a) for s, a in SHEETS}), fh, indent=1)
    print('frame terpotong:', len(clipped), sorted(set((c[0], c[2], c[4]) for c in clipped)))

if __name__ == '__main__': main()
