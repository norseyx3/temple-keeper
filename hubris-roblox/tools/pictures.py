"""Packs what tools/pictures.gd saved into src/shared/Pictures.luau: portraits (256 colours) and signs (16 greys, runs). python3 tools/pictures.py FOLDER"""
import sys, json, base64, os
from PIL import Image, ImageDraw
D = sys.argv[1]; J = json.load(open(D + '/tiles.json')); who = list(J['tiles'])
F, W = 96, 4
sheet = Image.new('RGBA', (F * W, F * -(-len(who) // W)))
for i, h in enumerate(who): sheet.paste(Image.open(f'{D}/face_{h}.png').convert('RGBA').resize((F, F), Image.LANCZOS), (i % W * F, i // W * F))
q = sheet.convert('RGB').quantize(256, method=Image.MEDIANCUT, dither=Image.FLOYDSTEINBERG)
pal = bytes((q.getpalette() + [0] * 768)[:768])
C, N = 64, 8
names = ['=' + k for k in sorted(set(J['cuts']) | {'ground'})] + J['signs']
rows = -(-len(names) // N)
art = Image.new('L', (C * N, C * rows))
for i, n in enumerate(names):
    if n[0] == '=':
        B = C * 4; im = Image.new('L', (B, B)); d = ImageDraw.Draw(im); at = lambda v: ((v[0] * .97 + 1) * B / 2, (v[1] * .97 + 1) * B / 2)
        if n == '=ground': d.ellipse([B * .04, B * .04, B * .96, B * .96], fill=255); d.ellipse([B * .14, B * .14, B * .86, B * .86], fill=170)
        else:
            for p in J['cuts'][n[1:]]: d.polygon([at(v) for v in p], fill=255)
    else: im = Image.open(f'{D}/sign_{n}.png').convert('RGBA').getchannel('A')
    art.paste(im.resize((C, C), Image.LANCZOS), (i % N * C, i // N * C))
grey = [(v + 8) // 17 for v in art.tobytes()]
runs = bytearray(); i = 0
while i < len(grey):
    n = 1
    while n < 16 and i + n < len(grey) and grey[i + n] == grey[i]: n += 1
    runs.append(grey[i] << 4 | n - 1); i += n
b = lambda x: base64.b64encode(bytes(x)).decode()
o = '--!nocheck\n-- Made by tools/pictures.gd and tools/pictures.py from the Godot game. Do not edit.\nreturn {\n'
o += f'face = {F}, across = {W}, sheet = {{{sheet.width}, {sheet.height}}},\ncell = {C}, row = {N}, art = {{{art.width}, {art.height}}},\n'
o += 'faces = {' + ', '.join(f'{h} = {i}' for i, h in enumerate(who)) + '},\n'
o += 'signs = {' + ', '.join(f'["{n}"] = {i}' for i, n in enumerate(names)) + '},\n'
o += 'tiles = {\n' + ''.join(f'\t{h} = {{' + ', '.join(f'{s} = {{"{t[0]}", "={t[1]}", {t[2][0]:.3f}, {t[2][1]:.3f}, {t[2][2]:.3f}, "{t[3]}"}}' for s, t in J['tiles'][h].items()) + '},\n' for h in who) + '},\n'
o += f'palette = "{b(pal)}",\n'
open('src/shared/Pictures.luau', 'w').write(o + f'runs = "{b(runs)}",\n}}\n')
open('src/shared/Faces.luau', 'w').write('-- Made by tools/pictures.py: the portraits, one palette number a dot. Do not edit.\nreturn "' + b(q.tobytes()) + '"\n')
print(len(names), 'signs', sheet.size, art.size, [os.path.getsize(f'src/shared/{x}.luau') for x in ('Pictures', 'Faces')])
q.convert('RGB').save(D + '/sheet.png'); art.save(D + '/art.png')
