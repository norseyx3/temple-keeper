"""The brushes: seamless noise, stone layouts and one way of painting stone, so every surface belongs to the same world.
Everything wraps round at the edges unless a function says otherwise. Fields are float32, 0 to 1 unless noted."""
import numpy as np
from scipy import ndimage as nd
from scipy.spatial import cKDTree
from PIL import Image, ImageDraw


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def blur(x, s, wrap="wrap"):
    return nd.gaussian_filter(x, s, mode=wrap)


def noise(rng, h, w, size, stretch=(1, 1)):
    """Soft seamless blotches about `size` pixels across, mean 0, spread 1."""
    f = np.fft.rfft2(rng.standard_normal((h, w)).astype(np.float32))
    ky = np.fft.fftfreq(h)[:, None] * size * stretch[0]
    kx = np.fft.rfftfreq(w)[None, :] * size * stretch[1]
    k2 = kx * kx + ky * ky
    out = np.fft.irfft2(f * k2 * np.exp(-k2 * 3.0), s=(h, w)).astype(np.float32)
    return (out - out.mean()) / (out.std() + 1e-9)


def grid(h, w):
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    return x, y


def wrapd(a, n):
    return (a + n / 2) % n - n / 2


class Layout:
    """Which stone each pixel is in (ids), how far it is from that stone's edge (d, pixels), and where on it (lx, ly, -1 to 1)."""
    def __init__(self, ids, d, lx, ly, n):
        self.ids, self.d, self.lx, self.ly, self.n = ids, d, lx, ly, n

    def each(self, rng, lo=-1.0, hi=1.0):
        return rng.uniform(lo, hi, self.n + 1).astype(np.float32)[self.ids]


def slabs(rng, h, w, rects, round_=14, wobble=2.5, wrap_y=True):
    """Cut stones from a list of (x, y, wide, tall)."""
    x, y = grid(h, w)
    x = x + noise(rng, h, w, 150) * wobble
    y = y + noise(rng, h, w, 150) * wobble
    ids = np.zeros((h, w), np.int32); d = np.full((h, w), -99, np.float32)
    lx = np.zeros((h, w), np.float32); ly = lx.copy()
    for i, (rx, ry, rw, rh) in enumerate(rects):
        dx = wrapd(x - rx - rw / 2, w)
        dy = wrapd(y - ry - rh / 2, h) if wrap_y else y - ry - rh / 2
        r = min(round_, rw / 2.2, rh / 2.2)
        qx = np.abs(dx) - rw / 2 + r; qy = np.abs(dy) - rh / 2 + r
        s = r - np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - np.minimum(np.maximum(qx, qy), 0)
        m = s > d
        d[m] = s[m]; ids[m] = i; lx[m] = (dx / (rw / 2))[m]; ly[m] = (dy / (rh / 2))[m]
    return Layout(ids, d, lx, ly, len(rects))


def courses(rng, w, y0, heights, wide, spread=0.35):
    """Rows of blocks. `wide` is how many to a row; joints never line up with the row above."""
    out = []; y = y0; last = 0.0
    for k, hh in enumerate(heights):
        n = wide if isinstance(wide, int) else wide[k % len(wide)]
        cut = np.arange(n) + rng.uniform(-spread, spread, n) * 0.5
        off = last + 0.5 + rng.uniform(-0.12, 0.12); last = off
        cut = (cut + off) / n * w
        for i in range(n):
            a = cut[i]; b = cut[i + 1] if i < n - 1 else cut[0] + w
            out.append((a, y, b - a, hh))
        y += hh
    return out


def pebbles(rng, h, w, nx, ny, jitter=0.36, soft=9.0):
    """Rough flagstones: a loose grid of points, every pixel to its nearest one, corners rounded off."""
    pts = np.array([[(i + 0.5 * (j % 2) + 0.5 + rng.uniform(-jitter, jitter)) * w / nx, (j + 0.5 + rng.uniform(-jitter, jitter)) * h / ny]
                    for j in range(ny) for i in range(nx)], np.float32)
    n = len(pts)
    tiled = np.concatenate([pts + [ox * w, oy * h] for oy in (-1, 0, 1) for ox in (-1, 0, 1)]).astype(np.float32)
    x, y = grid(h, w)
    wx = x + noise(rng, h, w, 110) * 4; wy = y + noise(rng, h, w, 110) * 4
    q = np.stack([wx.ravel(), wy.ravel()], 1)
    dist, idx = cKDTree(tiled).query(q, k=6, workers=-1)
    p0 = tiled[idx[:, 0]]
    e = []
    for k in range(1, 6):
        pk = tiled[idx[:, k]]
        e.append((dist[:, k] ** 2 - dist[:, 0] ** 2) / (2 * np.linalg.norm(pk - p0, axis=1)))
    e = np.stack(e)
    d = -soft * np.log(np.exp(-e / soft).sum(0))
    lx = (q[:, 0] - p0[:, 0]) / (w / nx / 2); ly = (q[:, 1] - p0[:, 1]) / (h / ny / 2)
    f = lambda a: a.reshape(h, w).astype(np.float32)
    return Layout((idx[:, 0] % n).reshape(h, w), f(d), f(lx), f(ly), n)


def planes(rng, h, w, size, soft=2.0):
    """Broad chisel cuts: flat facets at slightly different angles, like carved stone. Mean 0."""
    n = max(4, int(h * w / size / size))
    pts = rng.uniform(0, 1, (n, 2)) * [w, h]
    tiled = np.concatenate([pts + [ox * w, oy * h] for oy in (-1, 0, 1) for ox in (-1, 0, 1)]).astype(np.float32)
    x, y = grid(h, w)
    q = np.stack([x.ravel(), y.ravel()], 1)
    _, idx = cKDTree(tiled).query(q, k=1, workers=-1)
    t = rng.uniform(-1, 1, (n, 3)).astype(np.float32)[idx % n]
    o = (q - tiled[idx]) / size
    v = (t[:, 0] * o[:, 0] + t[:, 1] * o[:, 1] + t[:, 2] * 0.5).reshape(h, w).astype(np.float32)
    v = blur(v, soft)
    return (v - v.mean()) / v.std()


def cracks(rng, h, w, n, length=260, wide=2.6):
    """A few forked cracks, 0 to 1, where 1 is the crack."""
    s = 2; im = Image.new("L", (w * s, h * s)); dr = ImageDraw.Draw(im)
    def line(x, y, a, l, wd):
        while l > 0:
            step = rng.uniform(18, 44); nx = x + np.cos(a) * step; ny = y + np.sin(a) * step
            for ox in (-w, 0, w):
                for oy in (-h, 0, h):
                    dr.line([((x + ox) * s, (y + oy) * s), ((nx + ox) * s, (ny + oy) * s)], fill=255, width=max(1, int(wd * s)))
            x, y = nx, ny; l -= step; a += rng.uniform(-0.75, 0.75); wd *= 0.86
            if rng.random() < 0.22 and wd > 1.2: line(x, y, a + rng.choice([-1, 1]) * rng.uniform(0.6, 1.1), l * 0.5, wd * 0.7)
    for _ in range(n): line(rng.uniform(0, w), rng.uniform(0, h), rng.uniform(0, 6.28), length * rng.uniform(0.6, 1.2), wide)
    return blur(np.asarray(im.resize((w, h), Image.LANCZOS), np.float32) / 255, 0.7)


def hexes(*c):
    return np.array([[int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)] for s in c], np.float32)


def ramp(cols, v):
    """Brightness v picks a colour along the list, dark to light: this is what keeps shadows cool and lights warm."""
    t = np.clip(v, 0, 1) * (len(cols) - 1)
    xs = np.arange(len(cols))
    return np.stack([np.interp(t, xs, cols[:, k]) for k in range(3)], -1).astype(np.float32)


def mix(a, b, m):
    return a + (b - a) * m[..., None]


def normal(height, strength, wrap_y=True):
    gx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * 0.5 * strength
    gy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * 0.5 * strength
    if not wrap_y: gy[0] = gy[-1] = 0
    n = np.stack([-gx, gy, np.ones_like(gx)], -1)
    return n / np.linalg.norm(n, axis=-1, keepdims=True)


def light(height, strength, wrap_y=True, from_=(-0.35, 0.8)):
    """How much each spot faces a painter's lamp above and a little to the left, -1 to 1, 0 on the flat."""
    n = normal(height, strength, wrap_y)
    return np.clip(n[..., 0] * from_[0] + n[..., 1] * from_[1], -1, 1)


class Sheet:
    """One finished surface: colour, height in pixels, roughness and metal."""
    def __init__(self, col, height, rough=None, metal=None, wrap_y=True, relief=1.0):
        self.col, self.height, self.wrap_y, self.relief = col, height, wrap_y, relief
        self.rough = np.full(height.shape, 0.9, np.float32) if rough is None else rough
        self.metal = np.zeros(height.shape, np.float32) if metal is None else metal

    def save(self, at, name):
        n = normal(self.height, self.relief, self.wrap_y)
        ao = np.clip(1 - np.maximum(blur(self.height, 9) - self.height, 0) * 0.09, 0.35, 1)
        def out(a, f): Image.fromarray((np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f)
        out(self.col, f"{at}/{name}.png"); out(n * 0.5 + 0.5, f"{at}/{name}_n.png")
        out(np.stack([ao, self.rough, self.metal], -1), f"{at}/{name}_orm.png")


def stone(rng, lay, cols, gap=3.0, bevel=11.0, deep=9.0, vary=0.07, facet=70, cut=0.9, wear=0.5, base=0.52, grime=0.0, moss=None, ncrack=0, tilt=1.2, joint=None, wrap_y=True, wash=0.03, calm=70):
    """Paints a layout as cut stone. Heights are in pixels, brightness runs along the colour ramp."""
    h, w = lay.d.shape
    rag = noise(rng, h, w, 34) * 1.3                       # edges a hand would chip
    d = lay.d + rag * np.clip(lay.d / 6, 0, 1)
    up = smooth(gap * 0.3, gap + bevel, d)
    face = up ** 0.8
    pl = planes(rng, h, w, facet) * (0.22 + 0.78 * (1 - smooth(gap + bevel, gap + bevel + calm, d)))   # chips gather at the edges, the middle stays quiet
    lean = lay.each(rng) * lay.lx + lay.each(rng) * lay.ly
    height = face * deep * (1 + 0.18 * lay.each(rng)) + face * (pl * cut + lean * tilt)
    cr = cracks(rng, h, w, ncrack) * face if ncrack else None
    if cr is not None: height = height - cr * 3.5
    lit = light(blur(height, 1.0), 0.55, wrap_y)
    hollow = np.clip((blur(height, 14) - height) / deep, -1, 1)
    v = base + vary * lay.each(rng) + lit * 0.42 - np.maximum(hollow, 0) * 0.42 + np.maximum(-hollow, 0) * 0.05
    v += -lay.ly * 0.035 * face                            # each stone lighter at its top
    v += pl * 0.012 + noise(rng, h, w, 190) * wash + noise(rng, h, w, 46, (0.55, 1.5)) * 0.014
    rim = smooth(gap + bevel * 0.4, gap + bevel * 0.9, d) * (1 - smooth(gap + bevel * 1.0, gap + bevel * 1.9, d))
    v += rim * np.clip(0.35 + noise(rng, h, w, 90) * 0.6, 0, 1) * np.clip(0.4 + lit * 3, 0, 1) * wear * 0.42
    if cr is not None: v -= cr * 0.22
    v = v * (0.45 + 0.55 * smooth(0, gap + 3, d))
    col = ramp(cols, v)
    warm = noise(rng, h, w, 260)
    col = col * (1 + np.stack([warm * 0.018, warm * 0.002, -warm * 0.022], -1))
    if joint is not None: col = mix(col, ramp(joint, 0.45 + noise(rng, h, w, 40) * 0.08 + lit * 0.2), 1 - smooth(gap * 0.2, gap + 2.5, d))
    if grime: col = mix(col, col * np.array([0.72, 0.74, 0.82], np.float32), np.clip(smooth(0.2, 1.6, noise(rng, h, w, 170)) * grime, 0, 1))
    if moss is not None:
        m = smooth(0.35, 0.95, noise(rng, h, w, 120) * 0.42 + hollow * 1.4 + noise(rng, h, w, 26) * 0.10)
        col = mix(col, ramp(moss, 0.5 + lit * 0.5 + noise(rng, h, w, 18) * 0.09), m); height = height + m * 1.6
    return Sheet(col, height, np.clip(0.86 - rim * 0.1 + (1 - face) * 0.1, 0, 1), wrap_y=wrap_y, relief=0.42)


def carve(rng, sheet, mask, cols, raise_=5.0, bevel=5.0, base=0.6, metal=0.0, rough=0.6, sink=False):
    """Lays an ornament (a 0 to 1 mask) on a sheet as relief, in its own colours."""
    ins = nd.distance_transform_edt(np.pad(mask, ((0, 0), (64, 64)), "wrap") > 0.5)[:, 64:-64].astype(np.float32)
    up = smooth(0, bevel, ins) * (-1 if sink else 1)
    h = sheet.height + up * raise_
    lit = light(blur(up * raise_, 0.8), 0.6, False)
    near = np.clip(blur(mask, 7) - mask, 0, 1)
    v = base + lit * 0.5 + noise(rng, *mask.shape, 60) * 0.035 + smooth(bevel * 0.6, bevel, ins) * (1 - smooth(bevel, bevel * 2, ins)) * 0.06
    a = np.clip(mask, 0, 1)
    sheet.col = mix(sheet.col * (1 - near * 0.45)[..., None], ramp(cols, v), a)
    sheet.height = h; sheet.metal = sheet.metal * (1 - a) + metal * a; sheet.rough = sheet.rough * (1 - a) + rough * a
    return sheet


def drawn(h, w, f, s=3):
    """A mask from a drawing. f(draw, s) draws at s times the size; it must repeat across the width by itself."""
    im = Image.new("L", (w * s, h * s)); f(ImageDraw.Draw(im), s)
    return np.asarray(im.resize((w, h), Image.LANCZOS), np.float32) / 255
