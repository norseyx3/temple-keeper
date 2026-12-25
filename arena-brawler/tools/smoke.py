#!/usr/bin/env python3
"""Draws art/effects/fx_smoke.png: sixteen pictures of one puff. It swells out of a point, then goes from the outside in, one round after another."""
import os, numpy as np
from PIL import Image
S = 256; K = 3; N = S * K; y, x = np.mgrid[0:N, 0:N]; x = (x + .5) / N * 2 - 1; y = 1 - (y + .5) / N * 2
#        where it sits when full, its size, how soon it lets go (0 first, 1 last), how it drifts
PUFFS = [((-.02, -.04), .36, .85, (.0, .06)), ((-.34, -.14), .28, .5, (-.16, -.02)), ((.33, -.12), .27, .35, (.18, .0)), ((-.2, .24), .27, .65, (-.1, .14)), ((.19, .22), .25, .75, (.1, .16)),
         ((-.08, -.34), .22, .15, (-.04, -.1)), ((.18, -.33), .19, .05, (.08, -.1)), ((-.5, .08), .16, .1, (-.14, .06)), ((.5, .1), .15, .0, (.14, .08)), ((.02, .42), .16, .25, (.02, .16))]
ease = lambda t: t * t * (3 - 2 * t)
def frame(k):
    t = (k + .5) / 16; grown = 1 - (1 - min(1, t / .42)) ** 2.4; tone = np.zeros((N, N)); high = np.full((N, N), -9.); a = np.zeros((N, N), bool)
    for (px, py), r, late, (dx, dy) in PUFFS:
        go = np.clip((t - .34 - .36 * late) / .34, 0, 1); rr = r * (.3 + .7 * grown) * (1 - ease(go)) ** .8
        if rr < .012: continue
        cx = px * (.25 + .75 * grown) * 1.12 + dx * go * .75; cy = py * (.25 + .75 * grown) * 1.12 + dy * go * .75
        u = (x - cx) / rr; v = (y - cy) / rr; d = u * u + v * v; z = np.sqrt(np.clip(1 - d, 0, 1)); h = z * rr + r * .25; on = (d < 1) & (h > high)
        lit = (-.42 * u + .72 * v + .55 * z); lit = np.clip(lit, -3, 3); band = .60 + .23 / (1 + np.exp(-(lit - .12) * 26)) + .17 / (1 + np.exp(-(lit - .74) * 26))   # three tones, light from above on the left
        tone = np.where(on, band, tone); high = np.where(on, h, high); a |= d < 1
    p = np.where(a, tone, 0).reshape(S, K, S, K).sum((1, 3)); n = a.reshape(S, K, S, K).sum((1, 3)); g = np.where(n > 0, p / np.maximum(n, 1), 0)
    for _ in range(3):   # the edge keeps its own tone instead of going black
        q = np.pad(g, 1); w = np.pad(g > 0, 1); s = sum(np.roll(q, o, (0, 1)) for o in ((0, 1), (1, 0), (0, -1), (-1, 0))); c = sum(np.roll(w, o, (0, 1)).astype(int) for o in ((0, 1), (1, 0), (0, -1), (-1, 0))); g = np.where(g > 0, g, (s / np.maximum(c, 1))[1:-1, 1:-1])
    return np.dstack([g, g, g, n / K / K])
out = np.vstack([np.hstack([frame(r * 4 + c) for c in range(4)]) for r in range(4)])
Image.fromarray((out * 255).round().astype(np.uint8)).save(os.path.join(os.path.dirname(__file__), "../art/effects/fx_smoke.png"))
