#!/usr/bin/env python3
"""Desa awal ADVENTRA: tanah, objek, NPC, karakter, data gambar untuk Roblox, dan pratinjau. Butuh Pillow."""
import base64, math, os, random, sys
from collections import Counter, deque
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, 'tools'))
import character_art as ca
from character_art import P, outline, ramp, hexc, INK

T = 24
W, H = 48, 36
PW, PH = W*T, H*T
R = random.Random(21)
def rgb(s): return hexc(s)

# ====================== TANAH ======================
def noise(scale, seed):
    rr = random.Random(seed); gw, gh = (PW+400)//scale+3, (PH+400)//scale+3
    g = [[rr.random() for _ in range(gw)] for _ in range(gh)]
    def f(x, y):
        x = max(0, x); y = max(0, y)
        i, j = int(x//scale), int(y//scale); u, v = x/scale-i, y/scale-j
        u, v = u*u*(3-2*u), v*v*(3-2*v)
        a = g[j][i]*(1-u) + g[j][i+1]*u; b = g[j+1][i]*(1-u) + g[j+1][i+1]*u
        return a*(1-v) + b*v
    return f

def seg_dist(px, py, a, b):
    ax, ay, bx, by = a[0]*T, a[1]*T, b[0]*T, b[1]*T
    dx, dy = bx-ax, by-ay
    t = max(0, min(1, ((px-ax)*dx + (py-ay)*dy) / (dx*dx+dy*dy or 1)))
    return math.hypot(px-ax-t*dx, py-ay-t*dy)

# jalan tanah: (titik-titik dalam tile, setengah lebar dalam piksel)
PATHS = [
    ([(0, 21.5), (7, 21), (12, 19.6), (18, 19.8), (24, 20)], 28),
    ([(24, 20), (30, 19.8), (35, 19), (40, 20.2), (48, 19.5)], 28),
    ([(24, 21), (23.4, 26), (25, 30), (24.5, 36)], 27),
    ([(23, 15), (22, 10), (23.5, 6), (22.5, 0)], 22),
    ([(12, 19.6), (11.5, 14.5)], 15), ([(35, 19), (35.5, 15.5)], 17), ([(14, 21), (11, 25.5), (11.5, 28)], 15),
    ([(30, 20), (33, 25), (36, 26)], 14),
]
PLAZA = (24.0, 18.2, 7.0, 4.3)        # pusat x, y, radius x, y (tile)
POND = (38.0, 8.2, 6.2, 3.9)
FARM = (31, 27, 42, 33)               # petak ladang berpagar (tile)

def make_ground():
    big, med, small = noise(96, 1), noise(34, 2), noise(9, 3)
    edge = noise(14, 4); edge2 = noise(5, 5)
    im = Image.new('RGBA', (PW, PH)); px = im.load()
    kind = [[0]*PW for _ in range(PH)]   # 0 rumput, 1 tanah, 2 alun-alun, 3 air, 4 pasir, 5 ladang
    G = [rgb(c) for c in ('5f9e3c', '6cae42', '79bb48', '87c650', '97d05a')]
    DIRT = [rgb(c) for c in ('a9783f', 'bd8c4e', 'cda062', 'd9b075')]
    for y in range(PH):
        for x in range(PW):
            v = big(x, y)*0.55 + med(x, y)*0.33 + small(x, y)*0.12
            g = G[0] if v < .36 else G[1] if v < .47 else G[2] if v < .57 else G[3] if v < .66 else G[4]
            c, k = g, 0
            wob = (edge(x, y)-.5)*20 + (edge2(x, y)-.5)*7
            d = min(min(seg_dist(x, y, pts[i], pts[i+1]) - w for i in range(len(pts)-1)) for pts, w in PATHS_NEAR(x, y))  if PATHS_NEAR(x, y) else 999
            d += wob
            if d < 0:
                k = 1; t = med(x+300, y)*0.6 + small(x, y+200)*0.4
                c = DIRT[1] if t < .38 else DIRT[2] if t < .68 else DIRT[3]
                if d > -3: c = DIRT[0]
            elif d < 3: c = G[0]
            cx, cy, rx, ry = PLAZA
            e = (math.hypot((x-cx*T)/(rx*T), (y-cy*T)/(ry*T)) - 1) * ry*T + wob*1.5
            if e < 0: k = 2
            cx, cy, rx, ry = POND
            e = (math.hypot((x-cx*T)/(rx*T), (y-cy*T)/(ry*T)) - 1) * ry*T + wob*1.3
            if e < 0:
                k = 3
                c = rgb('9bd8ee') if e > -3 else rgb('59b4e0') if e > -14 else rgb('3f94d0') if e > -34 else rgb('3580c0')
            elif e < 9 and k == 0: k = 4; c = rgb('e6cc8c') if e > 4 else rgb('c9a866')
            fx0, fy0, fx1, fy1 = FARM
            if fx0*T+10 < x < fx1*T-10 and fy0*T+14 < y < fy1*T-6:
                k = 5; row = (y - fy0*T - 14) % 24
                c = rgb('6e4a30') if row < 3 else rgb('8a5f3c') if row < 12 else rgb('a2744a') if row < 16 else rgb('7c5436')
            px[x, y] = c; kind[y][x] = k
    cobble(im, kind)
    details(im, kind)
    return im, kind

_near = {}
def PATHS_NEAR(x, y):
    key = (x//48, y//48)
    if key not in _near:
        mx, my = key[0]*48+24, key[1]*48+24
        _near[key] = [(pts, w) for pts, w in PATHS if any(seg_dist(mx, my, pts[i], pts[i+1]) - w < 80 for i in range(len(pts)-1))]
    return _near[key]

def cobble(im, kind):
    """Alun-alun dari batu tak beraturan (sel Voronoi), bukan ubin berulang."""
    px = im.load(); S = 13
    rr = random.Random(9); seeds = {}
    for j in range(-1, PH//S+2):
        for i in range(-1, PW//S+2):
            seeds[i, j] = (i*S + rr.uniform(1, S-1) + (S/2 if j % 2 else 0), j*S + rr.uniform(2, S-2), rr.choice((0, 0, 1, 1, 2)))
    tones = [(rgb('dcc99a'), rgb('efdfb2'), rgb('bfa877')), (rgb('cfbd92'), rgb('e3d3a9'), rgb('b19d74')), (rgb('d8c08c'), rgb('ecd8a4'), rgb('b89c6a'))]
    def cell(x, y):
        i, j = x//S, y//S; best = []
        for di in (-2, -1, 0, 1):
            for dj in (-1, 0, 1):
                s = seeds.get((i+di, j+dj))
                if s: best.append((math.hypot(x-s[0], (y-s[1])*1.35), (i+di, j+dj), s))
        best.sort(); return best[0], best[1]
    moss = noise(22, 12)
    for y in range(PH):
        for x in range(PW):
            if kind[y][x] != 2: continue
            (d0, k0, s), (d1, _, _) = cell(x, y)
            if d1 - d0 < 2.1:
                c = rgb('7ea850') if moss(x, y) > .66 else rgb('a8976e')
            else:
                base, light, dark = tones[s[2]]
                c = light if (y < s[1]-2 and x < s[0]+2) else dark if y > s[1]+2 else base
            px[x, y] = c

def details(im, kind):
    d = ImageDraw.Draw(im); rr = random.Random(33)
    def on(x, y, k): return 2 <= x < PW-3 and 2 <= y < PH-4 and kind[y][x] == k and kind[y+3][x+2] == k
    for _ in range(2600):             # rumpun rumput
        x, y = rr.randrange(PW), rr.randrange(PH)
        if not on(x, y, 0): continue
        dk, lt = rgb('4c8832'), rgb('a6dc64')
        d.line([x, y, x+1, y+3], fill=dk); d.line([x+4, y, x+3, y+3], fill=dk); d.line([x+2, y-2, x+2, y+2], fill=lt)
    for _ in range(150):              # gerombol bunga kecil
        x, y = rr.randrange(PW), rr.randrange(PH)
        if not on(x, y, 0): continue
        col = rgb(rr.choice(('ffffff', 'f67ca8', 'ffd84a', 'b08cf4', 'ff8a50')))
        for _ in range(rr.randrange(3, 7)):
            a, b = x+rr.randrange(-9, 10), y+rr.randrange(-6, 7)
            if not on(a, b, 0): continue
            d.line([a-1, b, a+1, b], fill=col); d.line([a, b-1, a, b+1], fill=col); d.point((a, b), fill=rgb('f6b320'))
            d.point((a, b+2), fill=rgb('4c8832'))
    for _ in range(700):              # kerikil di tanah
        x, y = rr.randrange(PW), rr.randrange(PH)
        if not on(x, y, 1): continue
        w = rr.choice((1, 2, 2, 4))
        d.ellipse([x, y, x+w, y+max(1, w-1)], fill=rgb('a27b4c')); d.line([x, y, x+w-1, y], fill=rgb('ecd2a0'))
    for _ in range(110):              # riak air
        x, y = rr.randrange(PW), rr.randrange(PH)
        if on(x, y, 3) and on(x+9, y, 3): d.line([x, y, x+rr.randrange(3, 9), y], fill=rgb('a8dcf4'))
    for _ in range(14):               # daun teratai
        x, y = rr.randrange(int((POND[0]-5)*T), int((POND[0]+5)*T)), rr.randrange(int((POND[1]-3)*T), int((POND[1]+3)*T))
        if not all(on(x+a, y+b, 3) for a, b in ((-8, -5), (8, 5), (-8, 5), (8, -5))): continue
        d.ellipse([x-7, y-4, x+7, y+4], fill=rgb('2f8a4a'), outline=rgb('1f5c44')); d.arc([x-5, y-3, x+5, y+3], 180, 300, fill=rgb('7cd070'))
        d.polygon([(x, y), (x+8, y-3), (x+8, y+1)], fill=rgb('3f94d0'))
        if rr.random() < .5: d.ellipse([x-3, y-5, x+2, y-1], fill=rgb('ffc4da'), outline=rgb('b8507a')); d.point((x, y-3), fill=rgb('ffd84a'))
    fx0, fy0, fx1, fy1 = FARM          # tanaman ladang
    for y in range(fy0*T+22, fy1*T-10, 24):
        for x in range(fx0*T+20, fx1*T-16, 17):
            kindc = ((y//24) % 3)
            if kindc == 0: d.ellipse([x-5, y-5, x+5, y+3], fill=rgb('5aa63c'), outline=rgb('2c5c2a')); d.ellipse([x-2, y-4, x+2, y], fill=rgb('a6dc64'))
            elif kindc == 1:
                for a in (-3, 0, 3): d.line([x+a, y-7-(a == 0)*2, x, y+2], fill=rgb('4c9a36'), width=2)
                d.rectangle([x-1, y+1, x+1, y+3], fill=rgb('f08028'))
            else: d.ellipse([x-6, y-4, x+6, y+4], fill=rgb('f09a30'), outline=rgb('8a4a1c')); d.line([x, y-3, x, y+3], fill=rgb('c8701c')); d.line([x, y-6, x+2, y-4], fill=rgb('3c7a2c'), width=2)

# ====================== OBJEK ======================
def new(w, h):
    im = Image.new('RGBA', (w, h)); return im, ImageDraw.Draw(im)
def ink(im, col=(40, 30, 40, 255)):
    w, h = im.size; out = im.copy(); a, o = im.load(), out.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] == 0 and any(0 <= x+i < w and 0 <= y+j < h and a[x+i, y+j][3] == 255 for i, j in ((1,0),(-1,0),(0,1),(0,-1))): o[x, y] = col
    return out
def obj(w, h, fn, shade=None, line=(40, 30, 40, 255)):
    """Objek = bayangan lembut + gambar bergaris tepi."""
    im, d = new(w, h)
    if shade: cx, cy, rx, ry = shade; d.ellipse([cx-rx, cy-ry, cx+rx, cy+ry], fill=(24, 48, 30, 96))
    body, b = new(w, h); fn(b, body); im.alpha_composite(ink(body, line)); return im

LEAF = dict(oak=('24603a', '35823a', '56a83c', '86c844', 'c0e862'), dark=('17483c', '22653f', '35853f', '58a646', '8cc852'),
            gold=('7a4a20', 'a86a24', 'd4922c', 'eeb63c', 'ffe070'), pine=('143f3a', '1d5a42', '2c7846', '4a9a4a', '7cbc54'))
def foliage(im, cx, cy, rx, ry, tone, seed, leaf=5):
    g = [rgb(c) for c in LEAF[tone]]; rr = random.Random(seed); d = ImageDraw.Draw(im)
    d.ellipse([cx-rx+2, cy-ry+2, cx+rx-2, cy+ry-2], fill=g[0])
    pts = []
    for _ in range(int(rx*ry/7)):
        a, q = rr.uniform(0, 6.283), rr.random()**.5
        pts.append((cx+math.cos(a)*q*(rx-leaf), cy+math.sin(a)*q*(ry-leaf)))
    for x, y in sorted(pts, key=lambda p: p[1]):
        t = ((y-cy)/ry)*.75 + ((x-cx)/rx)*.35 + rr.uniform(-.18, .18)
        k = 3 if t < -.38 else 2 if t < .08 else 1
        d.ellipse([x-leaf, y-leaf+1, x+leaf, y+leaf], fill=g[k-1])
        d.ellipse([x-leaf+1, y-leaf, x+leaf-2, y+leaf-3], fill=g[k])
        d.line([x-2, y-leaf+1, x, y-leaf], fill=g[k+1]); d.point((x+2, y-1), fill=g[k+1])
def trunk(d, cx, by, w, h):
    d.polygon([(cx-w//2, by-h), (cx+w//2, by-h), (cx+w//2, by-6), (cx+w, by), (cx+2, by-3), (cx-2, by), (cx-w, by-1), (cx-w//2, by-7)], fill=rgb('8a5832'))
    d.line([cx-w//2+1, by-h, cx-w//2+1, by-6], fill=rgb('b67e48'), width=2); d.line([cx+w//2-1, by-h, cx+w//2-1, by-6], fill=rgb('5c3826'), width=2)
    for k in range(3): d.line([cx-1+k % 2*2, by-h+5+k*6, cx+k % 2*2, by-h+9+k*6], fill=rgb('5c3826'))
def tree(tone, seed, w=58, h=70, fruit=False):
    def fn(d, im):
        trunk(d, w//2, h-3, 11, 30)
        top = Image.new('RGBA', (w, h))
        foliage(top, w*.30, h*.45, w*.28, h*.22, tone, seed+1); foliage(top, w*.70, h*.45, w*.28, h*.22, tone, seed+2)
        foliage(top, w*.50, h*.30, w*.40, h*.28, tone, seed)
        im.alpha_composite(ink(top, rgb('153a30')))
        if fruit:
            d = ImageDraw.Draw(im); rr = random.Random(seed)
            for _ in range(9):
                x, y = rr.randrange(12, w-14), rr.randrange(12, int(h*.55))
                d.ellipse([x, y, x+4, y+4], fill=rgb('e8423c'), outline=rgb('7c1f2c')); d.point((x+1, y+1), fill=rgb('ffb0a0'))
    return obj(w, h, fn, (w//2+3, h-6, w*.38, 7))
def pine(seed, w=44, h=68):
    def fn(d, im):
        trunk(d, w//2, h-2, 9, 16)
        g = [rgb(c) for c in LEAF['pine']]; rr = random.Random(seed)
        for k, (top, bot, half) in enumerate(((24, 58, 21), (13, 43, 17), (2, 28, 13))):
            pts = [(w//2, top), (w//2+half, bot-4)]
            for i in range(half*2, -1, -5): pts.append((w//2-half+i, bot - (3 if (i//5) % 2 else -1)))
            pts.append((w//2-half, bot-4))
            layer, q = new(w, h)
            q.polygon(pts, fill=g[2]); q.polygon([(w//2, top+2), (w//2+half-2, bot-5), (w//2+2, bot-6)], fill=g[1])
            for _ in range(half*2):
                x, y = rr.randrange(w//2-half, w//2+half), rr.randrange(top, bot)
                if layer.getpixel((x, y))[3]: q.line([x, y, x-2, y+2], fill=g[3] if x < w//2 else g[0])
            q.line([(w//2-1, top+3), (w//2-half+4, bot-7)], fill=g[4])
            im.alpha_composite(ink(layer, rgb('0f3030')))
    return obj(w, h, fn, (w//2+2, h-5, 15, 6))

def stump():
    def fn(d, im):
        d.polygon([(5,10),(21,10),(22,19),(25,22),(18,21),(13,23),(9,21),(2,22),(5,18)], fill=rgb('8a5832'))
        d.line([7,13,7,19], fill=rgb('b67e48'), width=2); d.line([19,13,19,19], fill=rgb('5c3826'), width=2)
        d.ellipse([5,4,21,15], fill=rgb('e0b878'), outline=rgb('8a5832')); d.ellipse([9,7,17,12], outline=rgb('b88850')); d.point((13,9), fill=rgb('8a5832'))
    return obj(27, 26, fn, (14, 21, 13, 4))
def rock(w, h):
    def fn(d, im):
        d.polygon([(2,h-6),(3,h*.45),(w*.3,3),(w*.65,2),(w-4,h*.4),(w-3,h-5),(w*.6,h-2),(w*.2,h-3)], fill=rgb('8e92a8'))
        d.polygon([(3,h*.45),(w*.3,3),(w*.65,2),(w*.55,h*.45),(w*.25,h*.55)], fill=rgb('bfc4d4'))
        d.polygon([(w*.55,h*.45),(w-4,h*.4),(w-3,h-5),(w*.6,h-2)], fill=rgb('666a84'))
        d.line([w*.35,5,w*.55,4], fill=rgb('eef2fa')); d.line([w*.55,h*.45,w*.5,h*.75], fill=rgb('565a74'))
        d.ellipse([w*.15,h*.62,w*.4,h*.85], fill=rgb('5a9a40'))
    return obj(w, h, fn, (w//2+1, h-4, w//2-1, 4))
def bush(seed, berry=None, w=30, h=24):
    def fn(d, im):
        foliage(im, w*.5, h*.55, w*.47, h*.43, 'oak' if seed % 2 else 'dark', seed, 4)
        if berry:
            q = ImageDraw.Draw(im); rr = random.Random(seed)
            for _ in range(7):
                x, y = rr.randrange(6, w-8), rr.randrange(5, h-9); q.rectangle([x, y, x+2, y+2], fill=rgb(berry)); q.point((x, y), fill=rgb('ffffff'))
    return obj(w, h, fn, (w//2, h-3, w//2-2, 3))
def flowers(c, seed):
    def fn(d, im):
        rr = random.Random(seed)
        for x, y in ((5,9),(11,6),(17,10),(9,13),(15,15),(4,15)):
            d.line([x, y, x, y+5], fill=rgb('3c7a2c')); d.line([x, y+3, x+2, y+2], fill=rgb('5aa63c'))
            d.ellipse([x-2, y-2, x+2, y+2], fill=rgb(c)); d.point((x, y), fill=rgb('ffd84a'))
    return obj(22, 22, fn)
def mushrooms():
    def fn(d, im):
        for x, y, r in ((7, 9, 6), (16, 13, 4)):
            d.rectangle([x-2, y, x+1, y+6], fill=rgb('f2e6c8')); d.pieslice([x-r, y-r, x+r, y+r], 180, 360, fill=rgb('d8423c'))
            d.point((x-2, y-3), fill=rgb('ffffff')); d.point((x+2, y-2), fill=rgb('ffffff'))
    return obj(23, 22, fn, (11, 18, 10, 3))
def tuft():
    def fn(d, im):
        for x, h2, c in ((4,9,'4c8832'),(7,13,'6cae42'),(10,11,'97d05a'),(13,14,'5f9e3c'),(16,9,'87c650')): d.line([10, 17, x, 17-h2], fill=rgb(c), width=2)
    return obj(22, 19, fn, line=rgb('2c5c2a'))

def fence_h():
    def fn(d, im):
        for y in (9, 16): d.rectangle([0, y, 23, y+3], fill=rgb('b98050')); d.line([0, y, 23, y], fill=rgb('e0ac70'))
        for x in (3, 15):
            d.polygon([(x,6),(x+3,2),(x+6,6),(x+6,24),(x,24)], fill=rgb('9a6638')); d.line([x+1,6,x+1,23], fill=rgb('d0985c'), width=2)
    return obj(24, 27, fn, line=rgb('4a3022'))
def fence_v():
    def fn(d, im):
        d.rectangle([9, 0, 13, 26], fill=rgb('b98050')); d.line([9, 0, 9, 26], fill=rgb('e0ac70'))
        d.polygon([(7,8),(11,3),(16,8),(16,26),(7,26)], fill=rgb('9a6638')); d.rectangle([8,8,10,25], fill=rgb('d0985c'))
    return obj(24, 29, fn, line=rgb('4a3022'))

def shingles(d, pts, base, light, dark, w, h):
    m = Image.new('1', (w, h)); ImageDraw.Draw(m).polygon(pts, fill=1); a = m.load()
    rr = random.Random(len(pts)+w)
    for y in range(h):
        row = y // 6
        for x in range(w):
            if not a[x, y]: continue
            u = (x + (4 if row % 2 else 0)) % 9
            c = dark if (y % 6 == 5 or u == 0) else light if (y % 6 == 1 and 2 <= u <= 5) else base
            d.point((x, y), fill=c)

def house(roof, style):
    w, h = 128, 128
    def fn(d, im):
        # dinding
        d.rectangle([14, 62, 113, 118], fill=rgb('f0dcb0'))
        rr = random.Random(5)
        for _ in range(160): d.point((rr.randrange(15, 112), rr.randrange(64, 108)), fill=rgb(rr.choice(('dcc490', 'fcecc8'))))
        d.rectangle([14, 106, 113, 119], fill=rgb('9a9cb0'))
        for y in (106, 112):
            for x in range(14 + (6 if y == 112 else 0), 113, 13): d.rectangle([x, y, min(x+11, 113), y+5], fill=rgb('aeb0c4'), outline=rgb('6c6e86'))
        for x in (14, 45, 80, 109): d.rectangle([x, 62, x+4, 106], fill=rgb('8a5a36')); d.line([x+1, 62, x+1, 105], fill=rgb('b47c4a'))
        d.rectangle([14, 66, 113, 70], fill=rgb('8a5a36'))
        # pintu
        d.rounded_rectangle([50, 76, 77, 119], 12, fill=rgb('5c3826')); d.rounded_rectangle([53, 79, 74, 119], 10, fill=rgb('a86c3c'))
        for x in (58, 64, 69): d.line([x, 84, x, 118], fill=rgb('7c4c2c'))
        d.rectangle([68, 99, 71, 102], fill=rgb('ffd25a')); d.rectangle([46, 119, 81, 124], fill=rgb('8e92a8')); d.line([46, 119, 81, 119], fill=rgb('c8ccdc'))
        # jendela dengan kotak bunga
        for x in (22, 87):
            d.rectangle([x, 76, x+18, 96], fill=rgb('6e442a')); d.rectangle([x+2, 78, x+16, 94], fill=rgb('7cc8ec'))
            d.line([x+4, 80, x+8, 80], fill=rgb('ffffff')); d.line([x+4, 82, x+5, 82], fill=rgb('ffffff'))
            d.line([x+9, 78, x+9, 94], fill=rgb('6e442a'), width=2); d.line([x+2, 86, x+16, 86], fill=rgb('6e442a'))
            d.rectangle([x-2, 96, x+20, 101], fill=rgb('b07844'))
            for i in range(0, 20, 4): d.ellipse([x-1+i, 92, x+3+i, 96], fill=rgb(('f67ca8', 'ffffff', 'ffd84a')[i//4 % 3])); d.point((x+i+2, 96), fill=rgb('4c8832'))
        # cerobong & atap
        d.rectangle([88, 10, 103, 40], fill=rgb('a09088')); d.rectangle([86, 8, 105, 14], fill=rgb('7c6c68'))
        for y in (20, 28): d.line([88, y, 103, y], fill=rgb('7c6c68'))
        base, light, dark = (rgb(c) for c in roof)
        pts = [(4, 68), (30, 18), (97, 18), (123, 68)]
        shingles(d, pts, base, light, dark, w, h)
        d.line([(4, 68), (30, 18), (97, 18), (123, 68)], fill=dark, width=3); d.line([(30, 18), (97, 18)], fill=light, width=3)
        d.line([(4, 69), (123, 69)], fill=rgb('6e442a'), width=4); d.line([(5, 67), (122, 67)], fill=rgb('c89058'))
        if style == 'home':
            d.polygon([(46, 48), (64, 26), (82, 48)], fill=rgb('f0dcb0')); d.line([(44, 49), (64, 24), (84, 49)], fill=dark, width=4)
            d.ellipse([57, 33, 71, 47], fill=rgb('7cc8ec'), outline=rgb('6e442a'), width=2); d.line([64, 34, 64, 46], fill=rgb('6e442a'))
        else:
            d.rectangle([38, 40, 89, 60], fill=rgb('a86c3c'), outline=rgb('5c3826'), width=2); d.line([40, 43, 87, 43], fill=rgb('d09858'))
            if style == 'inn':
                d.rectangle([56, 45, 68, 57], fill=rgb('ffd25a')); d.arc([66, 47, 74, 55], 270, 90, fill=rgb('ffd25a'), width=2); d.rectangle([55, 43, 69, 46], fill=rgb('ffffff'))
            else:   # pandai besi: lambang palu
                d.line([54, 56, 70, 46], fill=rgb('7c4c2c'), width=3); d.polygon([(64, 42), (76, 44), (73, 52), (62, 48)], fill=rgb('c8ccdc'))
    return obj(w, h, fn, (66, 119, 60, 8))

def stall(c1, c2, goods):
    w, h = 76, 66
    def fn(d, im):
        for x in (8, 65): d.rectangle([x, 20, x+3, 60], fill=rgb('7c4c2c')); d.line([x+1, 20, x+1, 59], fill=rgb('b47c4a'))
        d.rectangle([5, 42, 71, 60], fill=rgb('a86c3c')); d.rectangle([5, 39, 71, 44], fill=rgb('d09858'))
        for x in range(16, 70, 11): d.line([x, 45, x, 59], fill=rgb('7c4c2c'))
        for i, x in enumerate(range(10, 62, 9)):
            if goods == 'fruit':
                col = ('e8423c', 'f09a30', '8ac83c', 'b054c0', 'ffd84a', 'e8423c')[i]
                for a, b in ((0, 36), (4, 36), (2, 33)): d.ellipse([x+a, b, x+a+5, b+5], fill=rgb(col), outline=rgb('5c2c2c')); d.point((x+a+1, b+1), fill=rgb('ffffff'))
            else:
                col = ('e8425c', '4aa8ee', '62c858', 'b070e8', 'ffc83c', '4aa8ee')[i]
                d.ellipse([x+1, 31, x+7, 39], fill=rgb(col), outline=rgb('2c2c4c')); d.rectangle([x+3, 27, x+5, 31], fill=rgb('d8e8f0')); d.point((x+3, 33), fill=rgb('ffffff'))
        for i in range(8):
            x = 2 + i*9; c = rgb(c1 if i % 2 == 0 else c2)
            d.polygon([(10+i*7, 3), (17+i*7, 3), (x+9, 19), (x, 19)], fill=c)
            d.pieslice([x, 14, x+9, 25], 0, 180, fill=c)
        d.line([(10, 3), (66, 3)], fill=rgb('6e442a'), width=2); d.line([(3, 19), (73, 19)], fill=rgb('6e442a'))
    return obj(w, h, fn, (39, 60, 36, 6))

def barrel():
    def fn(d, im):
        d.ellipse([3,17,19,27], fill=rgb('7c4c2c')); d.rectangle([3,7,19,22], fill=rgb('a86c3c')); d.rectangle([5,7,8,24], fill=rgb('d09858')); d.rectangle([16,7,19,22], fill=rgb('7c4c2c'))
        for y in (10, 19): d.rectangle([2, y, 20, y+2], fill=rgb('6c6e86')); d.line([3, y, 12, y], fill=rgb('c8ccdc'))
        d.ellipse([3,2,19,12], fill=rgb('d09858'), outline=rgb('7c4c2c')); d.line([7,6,15,6], fill=rgb('a86c3c')); d.line([7,9,15,9], fill=rgb('a86c3c'))
    return obj(23, 30, fn, (12, 25, 11, 4))
def crate():
    def fn(d, im):
        d.rectangle([2,3,21,23], fill=rgb('c08a50')); d.rectangle([2,3,21,7], fill=rgb('e0b070'))
        d.rectangle([5,10,18,20], outline=rgb('7c4c2c'), width=2); d.line([5,20,18,10], fill=rgb('7c4c2c'), width=2); d.line([2,8,21,8], fill=rgb('7c4c2c'))
    return obj(25, 27, fn, (13, 23, 12, 4))
def sacks():
    def fn(d, im):
        for x, y in ((2, 6), (13, 9)):
            d.ellipse([x, y+4, x+15, y+18], fill=rgb('d8bc84')); d.polygon([(x+4, y+6), (x+6, y), (x+10, y), (x+12, y+6)], fill=rgb('e8d0a0'))
            d.line([x+5, y+5, x+11, y+5], fill=rgb('7c4c2c'), width=2); d.arc([x+3, y+7, x+12, y+16], 20, 120, fill=rgb('a88c58'))
    return obj(31, 30, fn, (16, 26, 15, 4))
def well():
    def fn(d, im):
        for x in (8, 40): d.rectangle([x, 14, x+3, 40], fill=rgb('7c4c2c'))
        d.ellipse([4, 28, 47, 52], fill=rgb('8e92a8')); d.rectangle([4, 40, 47, 46], fill=rgb('8e92a8')); d.ellipse([4, 34, 47, 56], fill=rgb('8e92a8'))
        for y in (43, 49):
            for x in range(6 + (5 if y == 49 else 0), 42, 11): d.rectangle([x, y, x+9, y+5], fill=rgb('aeb0c4'), outline=rgb('6c6e86'))
        d.ellipse([4, 28, 47, 46], fill=rgb('c8ccdc'), outline=rgb('6c6e86')); d.ellipse([10, 31, 41, 43], fill=rgb('2a5c90')); d.line([16, 36, 26, 36], fill=rgb('8cd0f0'))
        d.line([26, 14, 26, 30], fill=rgb('e8d0a0')); d.rectangle([22, 27, 30, 34], fill=rgb('a86c3c'), outline=rgb('5c3826'))
        d.polygon([(0, 18), (26, 1), (52, 18)], fill=rgb('c8483c')); d.polygon([(26, 1), (52, 18), (26, 14)], fill=rgb('983038')); d.line([(2, 17), (26, 2)], fill=rgb('f08068'), width=2)
    return obj(53, 58, fn, (27, 52, 25, 6))
def lamp():
    def fn(d, im):
        d.rectangle([9, 14, 12, 46], fill=rgb('4c4a66')); d.line([10, 14, 10, 45], fill=rgb('8a88a8')); d.rectangle([6, 45, 15, 49], fill=rgb('6c6a88'))
        d.rectangle([5, 4, 16, 16], fill=rgb('ffd860')); d.rectangle([7, 6, 11, 13], fill=rgb('fff6c0')); d.line([10, 4, 10, 16], fill=rgb('4c4a66'))
        d.polygon([(3, 5), (10, 0), (18, 5)], fill=rgb('4c4a66')); d.rectangle([4, 16, 17, 18], fill=rgb('4c4a66'))
    return obj(22, 52, fn, (11, 48, 9, 3))
def board():
    def fn(d, im):
        for x in (5, 27): d.rectangle([x, 12, x+2, 34], fill=rgb('7c4c2c'))
        d.polygon([(1, 10), (17, 1), (34, 10)], fill=rgb('c8483c')); d.rectangle([3, 9, 31, 27], fill=rgb('b47c4a'))
        for x, y, c in ((6, 12, 'fff4d8'), (17, 11, 'f0e0b8'), (13, 20, 'fff4d8')): d.rectangle([x, y, x+8, y+6], fill=rgb(c)); d.line([x+2, y+3, x+6, y+3], fill=rgb('8a7a60')); d.point((x+4, y), fill=rgb('d8423c'))
    return obj(36, 37, fn, (17, 33, 15, 4))
def bench():
    def fn(d, im):
        for x in (4, 26): d.rectangle([x, 8, x+2, 22], fill=rgb('6e442a'))
        d.rectangle([2, 4, 31, 9], fill=rgb('b47c4a')); d.line([2, 4, 31, 4], fill=rgb('e0ac70'))
        d.rectangle([1, 13, 32, 18], fill=rgb('d09858')); d.line([1, 13, 32, 13], fill=rgb('f0c080'))
    return obj(34, 25, fn, (17, 22, 16, 3))
def table():
    def fn(d, im):
        d.rectangle([14, 14, 18, 26], fill=rgb('6e442a')); d.ellipse([2, 5, 31, 19], fill=rgb('a86c3c')); d.ellipse([2, 3, 31, 16], fill=rgb('d09858')); d.line([7, 6, 20, 5], fill=rgb('f0c080'))
        d.rectangle([8, 2, 12, 9], fill=rgb('ffd25a')); d.rectangle([8, 2, 12, 3], fill=rgb('ffffff')); d.ellipse([18, 7, 26, 11], fill=rgb('f0f0f0')); d.ellipse([20, 6, 24, 9], fill=rgb('c87838'))
    return obj(34, 30, fn, (17, 25, 15, 4))
def campfire():
    def fn(d, im):
        for x, y in ((2,17),(7,22),(15,24),(23,21),(25,15),(3,11),(21,9)): d.ellipse([x, y, x+7, y+5], fill=rgb('8e92a8'), outline=rgb('565a74'))
        d.line([8,23,25,15], fill=rgb('8a5832'), width=4); d.line([8,15,25,23], fill=rgb('6e442a'), width=4)
        d.polygon([(17,2),(23,11),(22,18),(17,21),(11,19),(10,12),(14,13)], fill=rgb('f06c28'))
        d.polygon([(17,8),(21,15),(17,20),(13,16)], fill=rgb('ffc83c')); d.line([17,15,17,18], fill=rgb('fff6c8'), width=2)
    return obj(34, 30, fn, (17, 23, 16, 5))
def anvil():
    def fn(d, im):
        d.rectangle([9, 16, 21, 24], fill=rgb('8a5832')); d.rectangle([11, 11, 19, 17], fill=rgb('565a74'))
        d.polygon([(1, 5), (27, 5), (27, 10), (21, 13), (9, 13), (7, 9)], fill=rgb('8e92a8')); d.line([2, 5, 27, 5], fill=rgb('e0e4f0'), width=2)
    return obj(30, 28, fn, (15, 24, 13, 4))
def hay():
    def fn(d, im):
        d.rounded_rectangle([2, 4, 32, 24], 8, fill=rgb('e8bc48'))
        rr = random.Random(4)
        for _ in range(60):
            x, y = rr.randrange(4, 30), rr.randrange(6, 22); d.line([x, y, x+3, y-1], fill=rgb(rr.choice(('fce080', 'b8882c'))))
        for x in (11, 23): d.line([x, 4, x, 24], fill=rgb('8a5832'), width=2)
    return obj(35, 28, fn, (18, 24, 17, 4))

def great_tree():
    w, h = 168, 168
    def fn(d, im):
        trunk(d, 84, 158, 36, 92)
        for a, b in (((72, 142), (46, 160)), ((96, 142), (124, 158)), ((80, 150), (70, 162))): d.line([a, b], fill=rgb('8a5832'), width=8); d.line([(a[0], a[1]-3), (b[0], b[1]-3)], fill=rgb('b67e48'), width=2)
        for x, y in ((76, 100), (90, 118), (82, 132)): d.line([x, y, x+3, y+18], fill=rgb('5c3826'), width=2)
        d.ellipse([77, 118, 93, 138], fill=rgb('2c1c24')); d.arc([77, 118, 93, 138], 200, 340, fill=rgb('b67e48'))
        top = Image.new('RGBA', (w, h))
        foliage(top, 40, 72, 38, 30, 'dark', 3, 8); foliage(top, 128, 72, 38, 30, 'dark', 4, 8)
        foliage(top, 84, 52, 66, 48, 'oak', 2, 9); foliage(top, 56, 76, 30, 22, 'oak', 5, 7); foliage(top, 114, 74, 30, 22, 'oak', 6, 7)
        im.alpha_composite(ink(top, rgb('153a30')))
        q = ImageDraw.Draw(im)
        for x, y in ((28, 82), (56, 94), (112, 92), (140, 78), (90, 24), (48, 42)):
            q.line([x, y-8, x, y], fill=rgb('5c3826')); q.rectangle([x-3, y, x+3, y+8], fill=rgb('ffd860'), outline=rgb('7c4c1c')); q.rectangle([x-1, y+2, x, y+6], fill=rgb('fff6c0'))
        for x in (70, 74, 90, 96): q.line([x, 92, x, 104], fill=rgb('d8423c'), width=2)
    return obj(w, h, fn, (90, 150, 70, 15))

SPRITES = {
    'oak1': tree('oak', 1), 'oak2': tree('dark', 7, 54, 66), 'oakgold': tree('gold', 11, 52, 64), 'apple': tree('oak', 17, 56, 66, True),
    'pine1': pine(2), 'pine2': pine(8, 46, 68), 'stump': stump(), 'rock1': rock(28, 23), 'rock2': rock(19, 16),
    'bush1': bush(1), 'bush2': bush(2, 'e8423c'), 'bush3': bush(3, '7a8cf8', 26, 21),
    'flw_red': flowers('e8506a', 1), 'flw_white': flowers('ffffff', 2), 'flw_blue': flowers('6c9cf8', 3), 'mush': mushrooms(), 'tuft': tuft(),
    'fence_h': fence_h(), 'fence_v': fence_v(),
    'house_red': house(('d0503e', 'f08060', '8c2c34'), 'home'), 'house_blue': house(('4878bc', '7cb0e4', '28487c'), 'inn'), 'house_smith': house(('8c6a9c', 'b894c4', '543c6c'), 'smith'),
    'stall_fruit': stall('d8423c', 'fff4d8', 'fruit'), 'stall_potion': stall('3c78c0', 'fff4d8', 'potion'),
    'barrel': barrel(), 'crate': crate(), 'sacks': sacks(), 'well': well(), 'lamp': lamp(), 'board': board(), 'bench': bench(),
    'table': table(), 'campfire': campfire(), 'anvil': anvil(), 'hay': hay(), 'great_tree': great_tree(),
}
FLAT = {'flw_red', 'flw_white', 'flw_blue', 'tuft', 'mush'}       # tidak menghalangi
FOOT = {   # lebar, tinggi kaki yang padat (tile)
    'oak1': (1, 1), 'oak2': (1, 1), 'oakgold': (1, 1), 'apple': (1, 1), 'pine1': (1, 1), 'pine2': (1, 1), 'stump': (1, 1), 'rock1': (1, 1), 'rock2': (1, 1),
    'bush1': (1, 1), 'bush2': (1, 1), 'bush3': (1, 1), 'fence_h': (1, 1), 'fence_v': (1, 1), 'house_red': (5, 3), 'house_blue': (5, 3), 'house_smith': (5, 3),
    'stall_fruit': (3, 1), 'stall_potion': (3, 1), 'barrel': (1, 1), 'crate': (1, 1), 'sacks': (1, 1), 'well': (2, 1), 'lamp': (1, 1), 'board': (1, 1),
    'bench': (1, 1), 'table': (1, 1), 'campfire': (1, 1), 'anvil': (1, 1), 'hay': (1, 1), 'great_tree': (3, 2),
}

# ====================== NPC ======================
def npc(spec, f):
    """NPC diam menghadap depan; tiap orang punya bentuk kepala, pakaian, dan benda sendiri."""
    p = dict(dx=0, dy=(0, 1)[f], lift=(0, 0), stride=0, arm='rest', sway=0)
    y = p['dy']; layers = []
    hair, cloth = ramp(*spec['hair']), ramp(*spec['cloth'])
    def lay(fn, line=True):
        c = P(); fn(c); layers.append(outline(c.im) if line else c.im)
    body = ramp(*spec.get('skin', ('ffe8d0', 'fbcfa6', 'd8946f')))
    who = spec['id']
    def base(c):
        ca.legs(c, 'down', p, cloth, ramp('a87848', '7c5030', '50321f'))
        c.rect(10, 26+y, 21, 37, body); c.oval(6, 6+y, 25, 27+y, body); c.oval(4, 16+y, 8, 21+y, body); c.oval(23, 16+y, 27, 21+y, body)
    lay(base)
    def clothes(c):
        hem = spec.get('hem', 39); flare = spec.get('flare', 2)
        c.poly([(10, 26+y), (21, 26+y), (21+flare, hem), (10-flare, hem)], cloth)
        for sx, hx in ((10, 7), (21, 24)):
            c.shape(lambda d, a=sx, b=hx: d.line([c.pt(a, 29+y), c.pt(b, 33+y)], fill=1, width=4), cloth); c.oval(hx-2, 32+y, hx+1, 35+y, body)
        if who == 'penjual': c.poly([(12, 29+y), (19, 29+y), (20, 39), (11, 39)], ramp('ffffff', 'f0e8d4', 'c8bc9c')); c.line([(12, 34+y), (19, 34+y)], rgb('c8483c'))
        elif who == 'pandai': c.poly([(11, 28+y), (20, 28+y), (21, 39), (10, 39)], ca.LEATHER); c.fill(12, 34+y, 19, 35+y, rgb('5f3b2a'))
        elif who == 'alkemis':
            c.line([(12, 27+y), (19, 37)], rgb('f2bc3c'), 2)
            for bx, col in ((12, 'e8425c'), (18, '4aa8ee')): c.fill(bx, 34+y, bx+2, 37+y, rgb(col)); c.dot(bx+1, 33+y, rgb('ffffff'))
        elif who == 'penjaga':
            c.poly([(11, 27+y), (20, 27+y), (19, 34+y), (12, 34+y)], ca.STEEL); c.fill(14, 29+y, 17, 32+y, rgb('c23a3c'))
        elif who == 'tetua': c.line([(15, 28+y), (15, 39)], rgb('f2bc3c')); c.line([(8, 38), (23, 38)], rgb('f2bc3c'))
        elif who == 'bunga': c.fill(10, 32+y, 21, 33+y, rgb('ffffff')); c.line([(9, 37), (22, 37)], rgb('ffffff'))
        else: c.fill(10, 33+y, 21, 34+y, ca.LEATHER[1])
    lay(clothes)
    def face(c):
        for i, ex in enumerate((10, 19)):
            if who == 'tetua': c.line([(ex, 19+y), (ex+1, 18+y), (ex+2, 19+y)], INK); continue
            c.fill(ex, 17+y, ex+2, 21+y, INK); c.fill(ex, 19+y, ex+2, 20+y, rgb(spec.get('eye', '5a3420'))); c.dot(ex, 18+y, rgb('ffffff'))
        c.line([(8, 23+y), (9, 23+y)], rgb('f68c80')); c.line([(22, 23+y), (23, 23+y)], rgb('f68c80'))
        if who in ('bunga', 'anak'): c.line([(14, 23+y), (15, 24+y), (16, 24+y), (17, 23+y)], rgb('96303c'))
        else: c.line([(15, 24+y), (16, 24+y)], rgb('b4705c'))
    lay(face, False)
    def head(c):
        def poly(pts, col=hair): c.poly([(a, b+y) for a, b in pts], col)
        def oval(a, b, d, e, col=hair): c.oval(a, b+y, d, e+y, col)
        fringe = lambda: [poly(t) for t in ([(6, 9), (15, 9), (8, 16)], [(12, 8), (20, 8), (16, 14)], [(18, 8), (26, 9), (23, 16)])]
        if who == 'penjual':
            oval(3, 11, 9, 22); oval(22, 11, 28, 22); oval(5, 4, 26, 15, ramp('f08060', 'c8483c', '8c2c34'))
            poly([(5, 11), (26, 11), (26, 13), (5, 13)], ramp('ffffff', 'f0e8d4', 'c8bc9c')); poly([(10, 23), (16, 21), (22, 23), (19, 26), (16, 23), (13, 26)])
        elif who == 'pandai':
            oval(8, 4, 23, 14, body); poly([(5, 12), (8, 10), (9, 17)]); poly([(26, 12), (23, 10), (22, 17)])
            poly([(8, 21), (12, 24), (16, 23), (20, 24), (24, 21), (22, 30), (16, 33), (9, 30)]); c.fill(8, 14+y, 12, 15+y, hair[2]); c.fill(19, 14+y, 23, 15+y, hair[2])
        elif who == 'alkemis':
            oval(5, 4, 26, 16); poly([(4, 11), (9, 10), (8, 29), (4, 26)]); poly([(22, 10), (27, 11), (27, 26), (23, 29)]); fringe()
            oval(11, 0, 20, 7)
            for gx in (9, 18): c.d.ellipse([c.pt(gx, 16+y), c.pt(gx+5, 22+y)], outline=rgb('f2bc3c'))
            c.line([(14, 19+y), (18, 19+y)], rgb('f2bc3c'))
        elif who == 'penjaga':
            oval(5, 3, 26, 18, ca.STEEL); poly([(5, 10), (8, 10), (9, 22), (5, 19)], ca.STEEL); poly([(26, 10), (23, 10), (22, 22), (26, 19)], ca.STEEL)
            c.fill(6, 11+y, 25, 12+y, rgb('f2bc3c')); poly([(14, 4), (15, -3), (19, -4), (17, 4)], ramp('ee6a58', 'c23a3c', '7f2234'))
        elif who == 'tetua':
            poly([(4, 10), (10, 8), (8, 22), (3, 24)]); poly([(27, 10), (21, 8), (23, 22), (28, 24)]); oval(8, 4, 23, 13, body)
            poly([(9, 22), (15, 21), (16, 22), (17, 21), (23, 22), (21, 31), (16, 37), (11, 31)]); c.fill(9, 14+y, 12, 15+y, hair[0]); c.fill(19, 14+y, 22, 15+y, hair[0])
        elif who == 'bunga':
            oval(0, 13, 8, 28); oval(23, 13, 31, 28); oval(5, 4, 26, 17); fringe()
            for bx in (5, 24): c.fill(bx-1, 13+y, bx+3, 15+y, rgb('ffffff'))
            for bx, col in ((9, 'ffd84a'), (13, 'ffffff'), (17, 'ffd84a')): c.fill(bx, 5+y, bx+2, 7+y, rgb(col))
        else:  # anak
            oval(5, 5, 26, 17); fringe(); poly([(14, 6), (17, 0), (19, 7)]); c.fill(21, 8+y, 25, 9+y, rgb('4aa8ee'))
    lay(head)
    def prop(c):
        if who == 'penjaga':
            c.fill(27, 6+y, 28, 44, ca.WOOD[1]); c.poly([(28, -2+y), (31, 5+y), (28, 9+y), (25, 5+y)], ca.STEEL)
        elif who == 'tetua':
            c.fill(3, 24+y, 4, 44, ca.WOOD[1]); c.oval(0, 19+y, 7, 26+y, ramp('d0fcff', '7fe8ff', '3f9cf0'))
        elif who == 'pandai':
            c.line([(24, 33+y), (30, 24+y)], ca.WOOD[1], 2); c.poly([(26, 20+y), (33, 25+y), (30, 29+y), (24, 24+y)], ca.STEEL)
        elif who == 'bunga':
            c.poly([(2, 34+y), (11, 34+y), (10, 40+y), (3, 40+y)], ramp('e0ac70', 'b47c4a', '7c4c2c'))
            for bx, col in ((3, 'f67ca8'), (6, 'ffffff'), (9, 'b08cf4')): c.oval(bx-1, 31+y, bx+2, 34+y, ramp('ffffff', col, col))
        elif who == 'anak': c.line([(24, 33+y), (31, 27+y)], ca.WOOD[0], 2); c.line([(25, 30+y), (28, 33+y)], ca.WOOD[1], 2)
    lay(prop)
    im = ca.blank()
    s = ImageDraw.Draw(im); ax, ay = ca.ANCHOR
    s.ellipse([ax-11, ay-4, ax+11, ay+2], fill=(24, 40, 30, 96))
    for l in layers: im.alpha_composite(l)
    return im

NPCS = [  # id, nama tampil, posisi kaki (tile), tampilan
    ('penjual', 'Bu Ranti', 17.5, 17.6, dict(hair=('a87848', '7c5030', '50321f'), cloth=('a8d868', '74a844', '48742c'), hem=40, flare=3)),
    ('alkemis', 'Sena', 30.5, 17.6, dict(hair=('9cf0d8', '48bca0', '287868'), cloth=('d890e0', 'a458b4', '6c3480'), hem=42, flare=4, eye='2f8a52')),
    ('tetua', 'Tetua Arga', 21.5, 17.6, dict(hair=('ffffff', 'e4e4ee', 'a8a8c0'), cloth=('b4946c', '866a48', '58432e'), hem=43, flare=3)),
    ('bunga', 'Melati', 26.5, 21.6, dict(hair=('ffc0d0', 'e87ca0', 'a84870'), cloth=('ffe890', 'f4c04c', 'b88028'), hem=40, flare=4, eye='8a3fd0')),
    ('penjaga', 'Penjaga Bima', 20.6, 23.6, dict(hair=('6c5a50', '463830', '2c221c'), cloth=('6fa0dc', '3d6cb4', '27437a'), skin=('f0c8a0', 'd8a478', 'aa7450'))),
    ('pandai', 'Empu Wira', 33.5, 18.6, dict(hair=('8c6a50', '644634', '3c2a20'), cloth=('b8b0a8', '847c78', '544e50'), skin=('e8b890', 'cc9468', '9c6844'))),
    ('anak', 'Dodo', 17.4, 22.6, dict(hair=('606078', '3a3a50', '222234'), cloth=('ff9c70', 'e86040', 'a83828'), hem=38)),
]

# ====================== TATA LETAK ======================
def layout(kind):
    objs = []      # (nama, x tengah, y bawah) dalam tile
    solid = [['.']*W for _ in range(H)]
    for ty in range(H):
        for tx in range(W):
            if sum(kind[ty*T+b][tx*T+a] == 3 for a in (4, 12, 20) for b in (4, 12, 20)) >= 4: solid[ty][tx] = '~'
    used = set()
    def cells(name, x, y):
        fw, fh = FOOT[name]
        x0 = int(math.floor(x - fw/2 + 0.001)); y0 = int(math.ceil(y - 0.001)) - fh
        return [(a, b) for a in range(x0, x0+fw) for b in range(y0, y0+fh) if 0 <= a < W and 0 <= b < H]
    def add(name, x, y):
        objs.append((name, x, y))
        if name not in FLAT:
            for a, b in cells(name, x, y): solid[b][a] = '#'; used.add((a, b))
        else: used.add((int(x), int(y-0.5)))
    # bangunan dan benda desa
    add('great_tree', 24.5, 16)
    add('house_red', 11.5, 14); add('house_blue', 35.5, 15); add('house_red', 11.5, 29); add('house_smith', 36.5, 25)
    add('stall_fruit', 17.5, 17); add('stall_potion', 30.5, 17)
    for n, x, y in (('barrel', 15.5, 17), ('crate', 15.5, 18), ('sacks', 19.6, 17), ('crate', 32.5, 17), ('barrel', 28.5, 17),
                    ('well', 14, 25), ('board', 28.5, 24), ('lamp', 20.5, 16), ('lamp', 28.5, 16), ('lamp', 18.5, 23), ('lamp', 30.5, 23),
                    ('lamp', 21.5, 27), ('lamp', 27.5, 13), ('bench', 22.5, 15), ('bench', 26.5, 15),
                    ('table', 29.5, 22), ('table', 31.5, 23), ('campfire', 30.5, 22), ('barrel', 32.5, 22), ('barrel', 39.5, 15),
                    ('crate', 32.5, 15), ('anvil', 34.5, 19), ('barrel', 32.5, 19), ('crate', 39.5, 25), ('sacks', 33.6, 25),
                    ('hay', 29.5, 29), ('hay', 29.5, 31), ('barrel', 8.5, 14), ('crate', 14.5, 29), ('sacks', 8.5, 29)):
        add(n, x, y)
    fx0, fy0, fx1, fy1 = FARM
    for x in range(fx0, fx1):
        if x not in (35, 36): add('fence_h', x+.5, fy0+1)
        add('fence_h', x+.5, fy1+1)
    for y in range(fy0+1, fy1): add('fence_v', fx0+.5, y+1); add('fence_v', fx1-.5, y+1)
    for x in (6, 7, 8, 9): add('fence_h', x+.5, 17)
    npc_cells = {(int(x), int(y-0.1)) for _, _, x, y, _ in NPCS}
    def free(tx, ty, grass=True):
        if not (0 <= tx < W and 0 <= ty < H) or (tx, ty) in used or (tx, ty) in npc_cells or solid[ty][tx] != '.': return False
        return not grass or all(kind[ty*T+b][tx*T+a] == 0 for a in (3, 12, 20) for b in (6, 14, 22))
    rr = random.Random(77)
    trees = ('oak1', 'oak1', 'oak2', 'oak2', 'pine1', 'pine2', 'oakgold', 'apple')
    def border(x, y): return min(x, W-1-x, (y-1)*1.3, (H-1-y)*1.2)
    # hutan tepi: kerapatan menurun ke dalam, posisi digeser acak
    for ty in range(1, H):
        for tx in range(W):
            b = border(tx, ty)
            if b < 4.2 and free(tx, ty, grass=b >= 1) and rr.random() < (0.95 if b < 1.5 else 0.6 if b < 3 else 0.25):
                add(rr.choice(trees), tx+.5+rr.uniform(-.25, .25), ty+1-rr.random()*.2)
    # taman kecil di sekitar alun-alun supaya tidak terasa kosong
    for x, y, n in ((19.4, 20.6, 'bush2'), (28.8, 20.4, 'bush1'), (20.4, 14.6, 'flw_red'), (28.6, 14.6, 'flw_blue'), (18.6, 19.4, 'flw_white'),
                    (29.6, 19.2, 'flw_red'), (21.3, 22.4, 'flw_blue'), (27.3, 23.2, 'flw_white'), (17.6, 21.6, 'rock2'), (26.4, 14.4, 'tuft')):
        add(n, x, y)
    # gerombol alam di dalam desa
    groups = [(8, 9), (17, 8), (29, 8), (16, 12), (30, 12), (7, 25), (18, 29), (20, 32), (29, 33), (43, 22), (42, 14), (8, 19), (16, 31), (31, 5), (44, 27), (5, 12)]
    for gx, gy in groups:
        for i in range(12):
            tx, ty = gx+rr.randrange(-3, 4), gy+rr.randrange(-2, 3)
            if not free(tx, ty): continue
            name = rr.choice(('bush1', 'bush2', 'bush3', 'rock1', 'rock2', 'stump', 'tuft', 'flw_red', 'flw_white', 'flw_blue', 'mush')) if i else rr.choice(trees)
            add(name, tx+.5, ty+1-rr.random()*.15)
    for _ in range(170):
        tx, ty = rr.randrange(3, W-3), rr.randrange(3, H-3)
        if free(tx, ty): add(rr.choice(('tuft', 'tuft', 'tuft', 'flw_red', 'flw_white', 'flw_blue', 'rock2', 'bush3')), tx+rr.uniform(.3, .7), ty+1-rr.random()*.3)
    for x, y in ((9.5, 15.5), (13.5, 15.5), (33.5, 15.8), (37.5, 15.8), (9.5, 30), (13.5, 30), (21.5, 19), (27.5, 18)):
        add(rr.choice(('flw_red', 'flw_white', 'flw_blue')), x, y)
    for _, _, x, y, _ in NPCS: solid[int(y-0.1)][int(x)] = '#'
    for y in range(H):   # tepi dunia
        solid[y][0] = solid[y][W-1] = '#'
    solid[0] = ['#']*W; solid[H-1] = ['#']*W
    return objs, [''.join(r) for r in solid]

SPAWN = (24.0, 20.5)

def reachable(rows):
    seen = {(int(SPAWN[0]), int(SPAWN[1]))}; q = deque(seen)
    while q:
        x, y = q.popleft()
        for a, b in ((1,0),(-1,0),(0,1),(0,-1)):
            n = (x+a, y+b)
            if n not in seen and 0 <= n[0] < W and 0 <= n[1] < H and rows[n[1]][n[0]] == '.': seen.add(n); q.append(n)
    return seen

# ====================== DATA UNTUK ROBLOX ======================
FRAME_W, FRAME_H, FRAME_AX, FRAME_AY = 60, 60, 30, 52
def crop_frame(im):
    ax, ay = ca.ANCHOR
    return im.crop((ax-FRAME_AX, ay-FRAME_AY, ax-FRAME_AX+FRAME_W, ay-FRAME_AY+FRAME_H))

def pack(items, width=1024):
    at = Image.new('RGBA', (width, width)); rects = {}; x = y = row = 0
    for name, im in sorted(items.items(), key=lambda kv: (-kv[1].height, kv[0])):
        if x + im.width > width: x, y, row = 0, y+row+1, 0
        assert y+im.height <= width, 'atlas penuh'
        at.paste(im, (x, y)); rects[name] = (x, y, im.width, im.height); x += im.width+1; row = max(row, im.height)
    return at.crop((0, 0, width, y+row)), rects

def compress(data):
    """LZ sederhana. Kontrol <128: literal (c+1 byte). >=128: salin (c-125 byte) dari jarak 2 byte."""
    out = bytearray(); lit = bytearray(); table = {}; i = 0; n = len(data)
    def flush():
        for k in range(0, len(lit), 128):
            part = lit[k:k+128]; out.append(len(part)-1); out.extend(part)
        lit.clear()
    while i < n:
        best = 0; dist = 0
        if i+3 <= n:
            key = data[i:i+3]; lst = table.setdefault(key, [])
            for j in reversed(lst[-24:]):
                if i-j > 65535: break
                l = 3
                while l < 130 and i+l < n and data[j+l] == data[i+l]: l += 1
                if l > best: best, dist = l, i-j
                if l == 130: break
            lst.append(i)
        if best >= 4:
            flush(); out.append(128+best-3); out += dist.to_bytes(2, 'little')
            for k in range(i+1, min(i+best, n-2), 3): table.setdefault(data[k:k+3], []).append(k)
            i += best
        else: lit.append(data[i]); i += 1
    flush(); return bytes(out)

def indexed(im):
    """Palet maksimal 256 warna: warna yang jarang dipakai digabung ke warna terdekat."""
    pix = [c if c[3] else (0, 0, 0, 0) for c in (im.get_flattened_data() if hasattr(im, 'get_flattened_data') else im.getdata())]
    order = []; mapping = {}
    for c, _ in Counter(pix).most_common():
        near = min(range(len(order)), key=lambda k: sum((a-b)**2 for a, b in zip(order[k], c)), default=None)
        if near is not None and (len(order) >= 256 or (len(order) >= 200 and sum((a-b)**2 for a, b in zip(order[near], c)) < 40)):
            mapping[c] = near
        else: mapping[c] = len(order); order.append(c)
    return order, bytes(mapping[c] for c in pix)

def write_images(images):
    folder = os.path.join(ROOT, 'src', 'shared', 'World', 'Images')
    os.makedirs(folder, exist_ok=True)
    for f in os.listdir(folder): os.remove(os.path.join(folder, f))
    total = 0
    for name, im in images.items():
        pal, idx = indexed(im)
        text = base64.b64encode(compress(idx)).decode(); total += len(text)
        parts = [text[i:i+150000] for i in range(0, len(text), 150000)]
        for n, part in enumerate(parts[1:], 2):
            open(os.path.join(folder, f'{name}_{n}.luau'), 'w').write(f'return "{part}"\n')
        chunk = [f'"{parts[0]}"'] + [f'require(script.Parent.{name}_{n})' for n in range(2, len(parts)+1)]
        colors = ''.join('%02x%02x%02x%02x' % c for c in pal)
        open(os.path.join(folder, f'{name}.luau'), 'w').write(
            f'-- Dibuat oleh tools/world_art.py. Jangan diedit.\nreturn {{\n\twidth = {im.width},\n\theight = {im.height},\n\tpalette = "{colors}",\n\tchecksum = {sum(idx)},\n\tdata = {{ {", ".join(chunk)} }},\n}}\n')
    return total

def main():
    ground, kind = make_ground()
    objs, rows = layout(kind)
    seen = reachable(rows)
    rows = [''.join('#' if c == '.' and (x, y) not in seen else c for x, c in enumerate(r)) for y, r in enumerate(rows)]
    for _, name, x, y, _ in NPCS:
        assert any((int(x)+a, int(y-.1)+b) in seen for a, b in ((1,0),(-1,0),(0,1),(0,-1))), name + ' tidak bisa didatangi'
    frames = {}
    for cls in ca.CLASSES:
        for d, view in enumerate(ca.DIRS, 1):
            view = {1: 'down', 2: 'left', 3: 'right', 4: 'up'}[d]
            frames[f'{cls}{d}idle'] = crop_frame(ca.frame(cls, view, 'idle', 0))
            frames[f'{cls}{d}idle2'] = crop_frame(ca.frame(cls, view, 'idle', 2))
            for i in range(4): frames[f'{cls}{d}walk{i+1}'] = crop_frame(ca.frame(cls, view, 'walk', i))
    for nid, _, _, _, spec in NPCS:
        spec = dict(spec, id=nid)
        for i in range(2): frames[f'npc_{nid}{i+1}'] = crop_frame(npc(spec, i))
    atlas, rects = pack({**SPRITES, **frames})
    images = {'atlas': atlas}
    cw, ch = PW//2, PH//2
    chunks = []
    for j in range(2):
        for i in range(2):
            n = f'ground{j*2+i+1}'; images[n] = ground.crop((i*cw, j*ch, (i+1)*cw, (j+1)*ch)); chunks.append((n, i*W//2, j*H//2, W//2, H//2))
    size = write_images(images)
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    for n, im in images.items(): im.save(os.path.join(ROOT, 'build', n + '.png'))
    shared = os.path.join(ROOT, 'src', 'shared', 'World')
    with open(os.path.join(shared, 'Art.luau'), 'w') as f:
        f.write('--!strict\n-- Dibuat oleh tools/world_art.py. Jangan diedit.\n')
        f.write('export type Item = { name: string, x: number, y: number, flat: boolean }\nexport type Npc = { id: string, title: string, x: number, y: number }\n')
        f.write(f'local Art = {{\n\ttile = {T},\n\tframe = {{ w = {FRAME_W}, h = {FRAME_H}, ax = {FRAME_AX}, ay = {FRAME_AY} }},\n')
        f.write('\tclasses = { ' + ', '.join(f'"{c}"' for c in ca.CLASSES) + ' },\n')
        f.write('\tground = {\n' + ''.join(f'\t\t{{ name = "{n}", x = {x}, y = {y}, w = {w}, h = {h} }},\n' for n, x, y, w, h in chunks) + '\t},\n')
        f.write('\tsprites = {\n' + ''.join(f'\t\t["{n}"] = {{ {", ".join(map(str, r))} }},\n' for n, r in sorted(rects.items())) + '\t} :: { [string]: { number } },\n')
        f.write('\tobjects = {\n' + ''.join(f'\t\t{{ name = "{n}", x = {x:.2f}, y = {y:.2f}, flat = {str(n in FLAT).lower()} }},\n' for n, x, y in objs) + '\t} :: { Item },\n')
        f.write('\tnpcs = {\n' + ''.join(f'\t\t{{ id = "{i}", title = "{t}", x = {x}, y = {y} }},\n' for i, t, x, y, _ in NPCS) + '\t} :: { Npc },\n}\n\nreturn Art\n')
    with open(os.path.join(shared, 'MapConfig.luau'), 'w') as f:
        f.write('--!strict\n-- Dibuat oleh tools/world_art.py (tata letak desa diubah di sana).\n-- "." bisa dilewati, "#" benda padat, "~" air.\n')
        f.write('export type MapData = {\n\tspawn: { x: number, y: number },\n\tsolid: { [string]: boolean },\n\trows: { string },\n}\n\n')
        f.write(f'local map: MapData = {{\n\tspawn = {{ x = {SPAWN[0]}, y = {SPAWN[1]} }},\n\tsolid = {{ ["#"] = true, ["~"] = true }},\n\trows = {{\n')
        f.write(''.join(f'\t\t"{r}",\n' for r in rows) + '\t},\n}\n\nreturn map\n')
    preview(ground, atlas, rects, objs)
    print('objek', len(objs), 'atlas', atlas.size, 'data', size, 'tile terjangkau', len(seen))

def compose(ground, atlas, rects, objs, people):
    world = ground.copy()
    cut = lambda n: atlas.crop((rects[n][0], rects[n][1], rects[n][0]+rects[n][2], rects[n][1]+rects[n][3]))
    items = []
    for n, x, y in objs:
        im = cut(n); items.append((0 if n in FLAT else y, im, (round(x*T - im.width/2), round(y*T - im.height))))
    for sprite, x, y in people: items.append((y, cut(sprite), (round(x*T)-FRAME_AX, round(y*T)-FRAME_AY)))
    for _, im, pos in sorted(items, key=lambda i: i[0]):
        layer = Image.new('RGBA', im.size); layer = im
        x, y = pos; sx, sy = max(0, -x), max(0, -y)
        if sx < im.width and sy < im.height and x < PW and y < PH:
            world.alpha_composite(im.crop((sx, sy, im.width, im.height)), (max(0, x), max(0, y)))
    return world

def preview(ground, atlas, rects, objs):
    people = [(f'npc_{n[0]}1', n[2], n[3]) for n in NPCS] + [('warrior1idle', SPAWN[0], SPAWN[1]), ('mage3walk2', 25.8, 19.6), ('ranger2walk1', 22.2, 22.2)]
    world = compose(ground, atlas, rects, objs, people)
    os.makedirs(os.path.join(ROOT, 'build'), exist_ok=True)
    world.convert('RGB').save(os.path.join(ROOT, 'build', 'desa.png'))

if __name__ == '__main__': main()
