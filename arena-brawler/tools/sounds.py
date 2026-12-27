#!/usr/bin/env python3
"""Makes the sounds that tell champions apart, as sounds/*.ogg: a swing for each melee champion, an impact for each kind of
weapon, every ability in its champion's own instrument, and a theme for each ultimate. Usage: python3 tools/sounds.py [part of a name]"""
import os, re, subprocess, sys, zlib
import math, numpy as np
from concurrent.futures import ThreadPoolExecutor
R = 32000
OUT = "sounds"; only = sys.argv[1] if len(sys.argv) > 1 else ""

def T(d): return np.arange(int(R * d)) / R
def pad(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o
def late(x, s): return np.concatenate([np.zeros(int(R * s)), x])
def env(t, a, d): return np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a) / d)
def hump(t, d, p=0.4): return np.sin(np.pi * np.clip(t / d, 0, 1) ** (np.log(0.5) / np.log(p))) ** 1.5
def noise(r, d, lo=20, hi=16000):
    n = int(R * d); f = np.fft.rfftfreq(n, 1 / R); s = np.fft.rfft(r.standard_normal(n)); g = 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    x = np.fft.irfft(s * g, n); return x / (np.abs(x).max() + 1e-9)
def chirp(t, f0, f1, k=1.0): u = t / t[-1]; return np.sin(2 * np.pi * np.cumsum(f0 + (f1 - f0) * u ** k) / R)
def whoosh(r, d, f0, f1, wide=500, peak=0.45):   # air pushed aside: a band of noise that travels
    t = T(d); return noise(r, d, 5, wide) * chirp(t, f0, f1) * hump(t, d, peak)
def boom(d, f0, f1, k=0.35): t = T(d); return chirp(t, f0, f1, k) * np.exp(-t * 4.5 / d)
def modes(t, f, parts, dec): return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * dec * (0.6 + 0.4 * m)) for m, a in parts if f * m < R * 0.45)
def string(r, f, d, bright=0.5):
    n = max(2, int(R / f)); buf = r.uniform(-1, 1, n); L = int(R * d); out = np.zeros(L); k = 0
    while k < L: m = min(n, L - k); out[k:k + m] = buf[:m]; k += m; buf = 0.997 * (bright * buf + (1 - bright) * np.roll(buf, 1))
    return out
def formant(x, peaks):
    f = np.fft.rfftfreq(len(x), 1 / R); g = sum(a * np.exp(-((f - c) / w) ** 2) for c, w, a in peaks); y = np.fft.irfft(np.fft.rfft(x) * g, len(x)); return y / (np.abs(y).max() + 1e-9)
def saw(t, f, vib=0.0): p = f * t + vib * np.sin(2 * np.pi * 5.5 * t) * f / 200; return 2 * (p % 1) - 1

# ---- instruments: (random, pitch, seconds) -> one note
def i_drum(r, f, d): t = T(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + 0.8 * np.exp(-t * 30))) / R) * np.exp(-t * 5 / d) + 0.5 * noise(r, d, 200, 3000) * np.exp(-t * 60)
def i_flute(r, f, d): t = T(d); return (np.sin(2 * np.pi * f * t + 0.3 * np.sin(2 * np.pi * 5 * t)) + 0.25 * np.sin(4 * np.pi * f * t) + 0.35 * noise(r, d, f * 0.9, f * 2.4)) * hump(t, d, 0.25)
def i_wood(r, f, d): t = T(d); return modes(t, f, [(1, 1), (3.93, 0.4), (9.2, 0.18)], 13) + 0.2 * noise(r, d, 900, 5000) * np.exp(-t * 120)
def i_harp(r, f, d): t = T(d); return string(r, f, d, 0.5) * np.exp(-t * 2.2 / d)
def i_pipa(r, f, d): t = T(d); return string(r, f, d, 0.8) * np.exp(-t * 4.0 / d) + 0.3 * noise(r, d, 2000, 8000) * np.exp(-t * 200)
def i_glass(r, f, d): t = T(d); return modes(t, f * 2, [(1, 1), (2.32, 0.6), (4.25, 0.35), (6.63, 0.2)], 5)
def i_bone(r, f, d): t = T(d); return modes(t, f * 2, [(1, 1), (2.76, 0.7), (5.4, 0.5)], 26) + 0.3 * noise(r, d, 1500, 6000) * np.exp(-t * 150)
def i_choir(r, f, d): t = T(d); x = sum(saw(t + k * 0.01, f * (1 + k * 0.004), 1.5) for k in (-1, 0, 1)); return formant(x, [(500, 120, 1), (900, 150, 0.7), (2500, 300, 0.2)]) * hump(t, d, 0.4)
def i_voice(r, f, d): t = T(d); return formant(saw(t, f, 2.5), [(f, 160, 1), (800, 130, 0.8), (1200, 160, 0.7), (2900, 300, 0.35)]) * hump(t, d, 0.35)
def i_bubble(r, f, d): t = T(d); return np.sin(2 * np.pi * np.cumsum(f * (1 + 0.9 * (t / d) ** 2)) / R) * env(t, 0.01, d * 0.3) + 0.4 * noise(r, d, 200, 1500) * env(t, 0.02, d * 0.3)
def i_metal(r, f, d): t = T(d); return modes(t, f * 2, [(1, 0.8), (1.52, 0.7), (2.74, 0.6), (3.76, 0.5), (5.2, 0.3)], 7) + 0.25 * noise(r, d, 3000, 9000) * np.exp(-t * 90)
def i_anvil(r, f, d): t = T(d); return modes(t, f * 4, [(1, 0.8), (1.41, 0.8), (1.93, 0.6), (2.67, 0.5)], 5) + 0.7 * np.sin(2 * np.pi * f * t) * np.exp(-t * 14)
def i_growl(r, f, d): t = T(d); return formant(saw(t, f, 6) * (0.6 + 0.4 * np.sin(2 * np.pi * 27 * t)) + 0.5 * noise(r, d, 80, 1200), [(280, 130, 1), (750, 220, 0.6), (1700, 300, 0.2)]) * hump(t, d, 0.3)
def i_screech(r, f, d): t = T(d); return np.sign(np.sin(2 * np.pi * np.cumsum(f * 2 * (1.25 - 0.5 * t / d) * (1 + 0.05 * np.sin(2 * np.pi * 70 * t))) / R)) * 0.5 * hump(t, d, 0.2)
def i_spark(r, f, d): t = T(d); return np.sign(np.sin(2 * np.pi * f * t)) * 0.3 * env(t, 0.002, d * 0.3) + noise(r, d, 1500, 14000) * (r.random(len(t)) > 0.93) * 1.2 * env(t, 0.002, d * 0.4)
def i_hiss(r, f, d): t = T(d); return noise(r, d, 3500, 9000) * (0.6 + 0.4 * np.sin(2 * np.pi * 24 * t)) * hump(t, d, 0.25) * 0.7 + 0.5 * np.sin(2 * np.pi * f * t + 3 * np.sin(2 * np.pi * 8 * t)) * hump(t, d)
def i_bowl(r, f, d): t = T(d); return modes(t, f, [(1, 1), (1.006, 0.8), (2.71, 0.5), (2.73, 0.4), (5.1, 0.2)], 2.2) * np.minimum(1, t * 60)
def i_gong(r, f, d): t = T(d); return modes(t, f, [(1, 1), (1.47, 0.8), (2.09, 0.7), (2.56, 0.6), (3.4, 0.5), (4.6, 0.4)], 3) * np.minimum(1, t * 90) + 0.2 * noise(r, d, 1500, 6000) * hump(t, d, 0.3)
def i_fire(r, f, d): t = T(d); return 0.8 * noise(r, d, 300, 2500) * (0.6 + 0.4 * noise(r, d, 1, 30)) * hump(t, d, 0.3) + modes(t, f * 2, [(1, 0.6), (2.76, 0.4)], 8)
def i_brass(r, f, d): t = T(d); e = hump(t, d, 0.3); return np.tanh(2.5 * e * sum(np.sin(2 * np.pi * f * k * t) / k ** (1.2 - 0.4 * 1) for k in range(1, 8))) * e
def i_horn(r, f, d): t = T(d); e = hump(t, d, 0.4); return sum(np.sin(2 * np.pi * f * k * t) / k ** 1.8 for k in range(1, 6)) * e
def i_music(r, f, d): t = T(d); return modes(t, f * 2, [(1, 1), (3.0, 0.3), (6.3, 0.15)], 9) + modes(t, f * 2.03, [(1, 0.5)], 9)
def i_shine(r, f, d): t = T(d); return formant(saw(t, f) + saw(t, f * 1.5) * 0.7 + saw(t, f * 2.007) * 0.6, [(1200 + 8 * f, 900, 1), (f * 2, 200, 0.5)]) * hump(t, d, 0.3)
def i_buzz(r, f, d): t = T(d); return formant(saw(t, f) * (0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 38 * t))), [(900, 400, 1), (2600, 700, 0.8)]) * hump(t, d, 0.3)
def i_pizz(r, f, d): t = T(d); return string(r, f, d, 0.62) * np.exp(-t * 14)
def i_organ(r, f, d): t = T(d); return sum(a * np.sin(2 * np.pi * f * k * t) for k, a in [(1, 1), (2, 0.6), (3, 0.35), (4, 0.4), (8, 0.15)]) * hump(t, d, 0.3)
def i_sand(r, f, d): t = T(d); return noise(r, d, 1200, 5200) * (0.5 + 0.5 * noise(r, d, 1, 60)) * hump(t, d, 0.3) + 0.6 * i_growl(r, f, d)

def i_seraph(r, f, d): return .7 * i_choir(r, f, d) + .45 * i_brass(r, f, d) + .5 * i_fire(r, f, d)
def i_fiddle(r, f, d): t = T(d); return formant(saw(t, f, 1.2) + .8 * saw(t, f * 1.414, 1.2), [(480, 150, 1), (1100, 250, .9), (2900, 500, .5)]) * hump(t, d, .2)   # two strings, a tritone apart: the devil's own interval
def i_whisper(r, f, d): t = T(d); return formant(noise(r, d, 300, 7000), [(f * 3, 90, 1), (f * 4.5, 130, .8), (3200, 500, .5)]) * hump(t, d, .3) * 1.6 + .6 * i_choir(r, f * 1.5, d)
def i_frost(r, f, d): t = T(d); return modes(t, f * 2, [(1, 1), (2.76, .5), (4.07, .5), (7.9, .3)], 9) + .5 * noise(r, d, 5000, 12000) * hump(t, d, .3) * (r.random(len(t)) > .6)
def i_ski(r, f, d): t = T(d); return .8 * i_horn(r, f, d) + .5 * noise(r, d, 1800, 5000) * hump(t, d, .5) * (.6 + .4 * np.sin(2 * np.pi * 7 * t))
def i_obsidian(r, f, d): t = T(d); return modes(t, f * 3, [(1, 1), (1.53, .8), (2.9, .5), (5.3, .4)], 14) + .7 * noise(r, d, 150, 900) * hump(t, d, .4)
def i_crone(r, f, d): t = T(d); return formant(saw(t, f * (1 + .03 * np.sin(2 * np.pi * 11 * t)), 1.3), [(700, 140, 1), (1700, 220, .9), (2500, 300, .6)]) * hump(t, d, .15) + .35 * i_wood(r, f * 2, d)
def i_reed(r, f, d): return .8 * i_flute(r, f, d) + .55 * i_bubble(r, f * .5, d)
def i_boulder(r, f, d): t = T(d); return .9 * i_growl(r, f, d) + .8 * noise(r, d, 60, 700) * (np.sin(2 * np.pi * 17 * t) > .3) * hump(t, d, .35)   # rock on rock
def i_barley(r, f, d): t = T(d); return .7 * i_flute(r, f, d) + .5 * i_wood(r, f * .5, d) + .35 * noise(r, d, 2500, 6500) * hump(t, d, .4)
def i_pipes(r, f, d): t = T(d); return formant(saw(t, f, .9) + .7 * saw(t, f * 1.004, .9) + .8 * saw(t, f * .5, 1.), [(900, 200, 1), (1500, 260, .9), (3100, 500, .5)]) * np.minimum(1, t * 30) * np.minimum(1, (d - t) * 20)   # a drone that never lets go
def i_lyre(r, f, d): return .8 * i_harp(r, f, d) + .5 * i_shine(r, f * 2, d)
def i_deep(r, f, d): t = T(d); return .8 * i_growl(r, f, d) + .7 * i_bubble(r, f * 2, d) + .5 * chirp(t, f * 3, f * 1.5) * hump(t, d, .4)
def i_straw(r, f, d): t = T(d); return .8 * i_voice(r, f, d) + .5 * noise(r, d, 3000, 9000) * hump(t, d, .3) * (r.random(len(t)) > .5)
def i_hoard(r, f, d): t = T(d); return .9 * i_growl(r, f, d) + .5 * modes(t, f * 11, [(1, 1), (1.34, .7), (1.87, .6), (2.41, .4)], 12) * (r.random(len(t)) > .2)
def i_conch(r, f, d): return .9 * i_horn(r, f, d) + .5 * i_fire(r, f, d) + .35 * i_wood(r, f * 2, d)
def i_wing(r, f, d): t = T(d); return i_obsidian(r, f * 1.5, d) * .7 + .8 * noise(r, d, 400, 2600) * np.maximum(0, np.sin(2 * np.pi * 13 * t)) * hump(t, d, .3) + .4 * i_whisper(r, f, d)
def i_night(r, f, d): t = T(d); return .8 * i_voice(r, f * (1 + 0), d) + .5 * i_fiddle(r, f * .5, d) + .3 * noise(r, d, 300, 1200) * hump(t, d, .5)
def i_road(r, f, d): return .8 * i_flute(r, f, d) + .9 * i_bone(r, f * .75, d) + .4 * i_drum(r, 90, d)
def i_bugle(r, f, d): t = T(d); return formant(saw(t, f, 1.05), [(620, 160, 1), (1250, 200, 1), (2300, 400, .6)]) * np.minimum(1, t * 60) * np.minimum(1, (d - t) * 14)
def i_clock(r, f, d): t = T(d); return modes(t, f, [(1, 1), (2.0, .6), (2.4, .7), (3.0, .3), (5.95, .4)], 3.2) + .4 * i_wood(r, f * 5, d)
def i_epic(r, f, d): return .8 * i_harp(r, f, d) + .55 * i_choir(r, f, d)
def i_swan(r, f, d): t = T(d); return .8 * i_voice(r, f, d) + .5 * i_glass(r, f * 2, d) + .4 * i_flute(r, f * .5, d)
def i_clay(r, f, d): return .8 * i_pizz(r, f, d) + .7 * i_wood(r, f * .5, d) + .4 * i_reed(r, f, d)
def i_forge(r, f, d): return .7 * i_anvil(r, f * 1.5, d) + .6 * i_bone(r, f, d) + .35 * i_fire(r, f, d)
def i_ulster(r, f, d): return .85 * i_flute(r, f, d) + .8 * i_drum(r, f * .25, d)
def i_warp(r, f, d): return .8 * i_growl(r, f, d) + .55 * i_pipes(r, f * 2, d) + .5 * i_drum(r, f * .5, d)
def i_herald(r, f, d): return .8 * i_brass(r, f, d) + .5 * i_metal(r, f * 2, d) + .3 * i_choir(r, f * .5, d)   # a trumpet with a sword behind it
def i_grail(r, f, d): return .8 * i_choir(r, f, d) + .6 * i_bowl(r, f * 2, d)
def i_tilt(r, f, d): return .75 * i_metal(r, f, d) + .5 * i_horn(r, f * .5, d)
def i_traitor(r, f, d): return .7 * i_fiddle(r, f, d) + .6 * i_metal(r, f * .75, d) + .4 * i_growl(r, f * .5, d)
def i_chapel(r, f, d): return .8 * i_horn(r, f, d) + .7 * i_wood(r, f * .5, d) + .4 * i_bone(r, f, d)
def i_sistrum(r, f, d): t = T(d); return .6 * i_pizz(r, f, d) + .7 * modes(t, f * 6, [(1, 1), (1.41, .8), (2.13, .6)], 10) * (np.sin(2 * np.pi * 22 * t) > -.2)
def i_wizard(r, f, d): return .8 * i_glass(r, f, d) + .5 * i_flute(r, f * .5, d) + .3 * i_spark(r, f, d)
def i_fay(r, f, d): return .8 * i_voice(r, f, d) + .5 * i_whisper(r, f, d) + .5 * i_harp(r, f * .5, d)
def i_court(r, f, d): return .8 * i_harp(r, f, d) + .5 * i_flute(r, f, d)
def i_kubing(r, f, d): t = T(d); return .8 * i_reed(r, f, d) + .6 * formant(saw(t, f * .5, 1.), [(500 + 700 * abs(math.sin(f)), 150, 1), (2100, 300, .6)]) * np.exp(-t * 6)   # a bamboo jaw harp under the reed
def i_aulos(r, f, d): t = T(d); return formant(saw(t, f, 1.1) + .7 * saw(t, f * 1.5, 1.1), [(900, 220, 1), (1900, 320, .8)]) * hump(t, d, .12) + .5 * i_drum(r, 100, d)   # two pipes and a frame drum
def i_unhurt(r, f, d): return .8 * i_metal(r, f, d) + .5 * i_bubble(r, f * .5, d) + .4 * i_horn(r, f * .5, d)
def i_seer(r, f, d): return .7 * i_bowl(r, f, d) + .5 * i_whisper(r, f, d) + .5 * i_flute(r, f * 2, d)
def i_spring(r, f, d): return .75 * i_bubble(r, f, d) + .6 * i_harp(r, f * 2, d) + .3 * i_voice(r, f, d)
def i_nile(r, f, d): return .8 * i_harp(r, f, d) + .5 * i_reed(r, f, d) + .3 * i_choir(r, f * .5, d)
def i_cup(r, f, d): return .8 * i_glass(r, f, d) + .5 * i_harp(r, f, d) + .3 * i_bubble(r, f, d)
def i_west(r, f, d): t = T(d); return .7 * i_flute(r, f, d) + .8 * noise(r, d, 500, 2600) * hump(t, d, .4) + .4 * i_harp(r, f, d)
def i_uruk(r, f, d): return .7 * i_brass(r, f, d) + .8 * i_drum(r, f * .4, d) + .4 * i_harp(r, f, d)
def i_steppe(r, f, d): return .7 * i_growl(r, f, d) + .8 * i_drum(r, f, d) + .5 * i_wood(r, f * 2, d)
def i_shining(r, f, d): return .7 * i_shine(r, f * 2, d) + .6 * i_pizz(r, f, d) + .4 * i_drum(r, 120, d)
GR = [0, 1, 3, 5, 7, 8, 10, 12]; EG = [0, 1, 4, 5, 7, 8, 11, 12]; CN = [0, 2, 4, 7, 9, 12, 14, 16]; JP = [0, 1, 5, 7, 8, 12, 13, 17]; NO = [0, 2, 3, 7, 10, 12, 14, 15]; AM = [0, 3, 5, 7, 10, 12, 15, 17]; BR = [0, 2, 4, 5, 7, 9, 10, 12]
WHO = {  # instrument, pitch, scale, theme (steps of the scale), beat of the theme in seconds
 "dionysus": (i_aulos, 277, GR, [0, 2, 1, 4, 2, 5], .11), "caeneus": (i_unhurt, 185, GR, [0, 4, 4, 7], .18), "tiresias": (i_seer, 311, GR, [7, 5, 4, 1, 0], .2), "hermaphroditus": (i_spring, 349, GR, [2, 4, 3, 5, 4], .15), "antinous": (i_nile, 370, EG, [4, 2, 3, 1, 0], .18),
 "ganymede": (i_cup, 554, GR, [0, 2, 4, 7, 5], .11), "zephyrus": (i_west, 466, GR, [0, 3, 2, 5, 7], .12), "gilgamesh": (i_uruk, 165, EG, [0, 2, 4, 7, 4], .17), "enkidu": (i_steppe, 98, EG, [0, 0, 2, 0], .16), "asushunamir": (i_shining, 494, EG, [0, 2, 1, 4, 2, 5], .09),
 "cu_chulainn": (i_ulster, 392, BR, [0, 4, 2, 5, 4, 7], .12), "riastrad": (i_warp, 110, NO, [0, 0, 1, 0, 4], .15), "arthur": (i_herald, 196, BR, [0, 2, 4, 4, 7], .16), "galahad": (i_grail, 294, BR, [0, 4, 5, 7], .24), "lancelot": (i_tilt, 262, BR, [4, 2, 4, 7], .13), "mordred": (i_traitor, 175, NO, [7, 4, 2, 0], .17), "gawain": (i_chapel, 147, BR, [0, 0, 2, 4, 1], .18),
 "bastet": (i_sistrum, 466, EG, [0, 1, 4, 3, 5], .09), "merlin": (i_wizard, 330, BR, [7, 5, 4, 2, 4], .16), "morgan": (i_fay, 349, NO, [5, 4, 2, 3, 0], .22), "guinevere": (i_court, 440, BR, [0, 2, 1, 4, 3], .15), "lakapati": (i_kubing, 294, CN, [0, 2, 3, 2, 4, 5], .13),
 "raijin": (i_drum, 98, JP, [0, 0, 3, 0, 5], .13), "xochipilli": (i_flute, 523, AM, [0, 2, 4, 3, 5], .15), "wukong": (i_wood, 330, CN, [5, 4, 2, 4, 5, 7], .1), "hyacinthus": (i_harp, 392, GR, [0, 2, 4, 7], .17),
 "thoth": (i_glass, 220, EG, [4, 2, 1, 0], .2), "persephone": (i_music, 494, GR, [0, 2, 4, 5, 7], .14), "ah_puch": (i_bone, 262, AM, [4, 3, 1, 0, 0], .16), "tuer_shen": (i_pipa, 587, CN, [2, 4, 5, 4, 7], .12),
 "hades": (i_choir, 110, GR, [0, 1, 0], .34), "poseidon": (i_bubble, 147, GR, [0, 3, 1, 4], .2), "achilles": (i_metal, 294, GR, [0, 4, 7], .18), "polyphemus": (i_growl, 73, GR, [0, 0], .42), "camazotz": (i_screech, 622, AM, [5, 3, 4, 1], .14),
 "zeus": (i_spark, 220, GR, [7, 4, 0], .2), "atalanta": (i_pizz, 330, GR, [0, 4, 0, 4, 7], .12), "medusa": (i_hiss, 370, GR, [1, 0, 1], .3), "hun_batz": (i_flute, 330, AM, [0, 5, 2, 6, 3], .1), "pythia": (i_bowl, 349, GR, [0, 4, 2], .26),
 "siren": (i_voice, 659, GR, [4, 5, 3, 1], .26), "patroclus": (i_metal, 392, GR, [0, 2, 4, 5], .16), "hou_yi": (i_gong, 196, CN, [0, 3, 5], .24), "ne_zha": (i_fire, 740, CN, [0, 2, 3, 5, 7], .11), "set": (i_sand, 98, EG, [0, 1, 0, 2], .2),
 "horus": (i_brass, 262, EG, [0, 4, 7], .2), "loki": (i_music, 311, NO, [0, 3, 1, 5, 2], .11), "thor": (i_anvil, 110, NO, [0, 3, 0], .24), "eitri": (i_forge, 131, NO, [0, 0, 3, 0, 4, 0], .15), "uriel": (i_seraph, 220, GR, [0, 4, 3, 7], .22), "mephisto": (i_fiddle, 294, NO, [4, 5, 4, 3, 2, 1, 0], .09), "hecate": (i_whisper, 208, GR, [0, 3, 1, 3, 0], .2), "skadi": (i_ski, 247, NO, [0, 4, 3, 5], .17), "itztlacoliuhqui": (i_obsidian, 139, AM, [5, 3, 1, 0], .26), "baba_yaga": (i_crone, 175, NO, [0, 1, 0, 3, 1, 4], .12), "sequana": (i_reed, 440, CN, [0, 2, 4, 2, 5], .17), "khione": (i_frost, 523, GR, [7, 5, 6, 4, 2], .15), "heimdall": (i_horn, 175, NO, [0, 3, 5], .36), "quetzalcoatl": (i_flute, 740, AM, [5, 6, 4, 2, 0], .13),
 "asag": (i_boulder, 65, AM, [0, 0, 1, 0], .3), "geb": (i_barley, 196, EG, [0, 1, 3, 1, 4], .19), "dullahan": (i_pipes, 233, NO, [4, 4, 3, 1, 0], .13), "ishtar": (i_lyre, 330, EG, [0, 3, 4, 7, 5], .13), "tiamat": (i_deep, 82, EG, [3, 1, 0, 1], .28), "morana": (i_straw, 415, NO, [0, 2, 4, 2, 1], .21),
 "fafnir": (i_hoard, 69, NO, [3, 2, 1, 0], .3), "xiuhtecuhtli": (i_conch, 147, AM, [0, 0, 2, 4], .2), "itzpapalotl": (i_wing, 277, AM, [4, 5, 3, 0], .12), "lilith": (i_night, 311, EG, [1, 0, 3, 1, 0], .19), "ek_chuah": (i_road, 247, AM, [0, 2, 0, 3, 2, 0], .13),
 "barbatos": (i_bugle, 233, NO, [0, 3, 3, 5, 3], .14), "zurvan": (i_clock, 165, EG, [4, 2, 1, 0], .36), "calliope": (i_epic, 349, GR, [0, 2, 2, 4, 2, 2, 5], .12), "caer_ibormeith": (i_swan, 466, NO, [4, 2, 3, 0], .27), "geshtinanna": (i_clay, 262, EG, [0, 3, 2, 4, 3], .15),
 "chang_e": (i_glass, 392, CN, [7, 5, 4, 2, 0], .14), "hephaestus": (i_anvil, 165, GR, [0, 0, 4, 0, 0], .13), "ra": (i_shine, 311, EG, [0, 2, 4, 7], .2), "freya": (i_harp, 233, NO, [0, 3, 5, 7], .15), "khepri": (i_buzz, 185, EG, [0, 1, 2, 4], .16),
 "arachne": (i_pizz, 784, GR, [7, 6, 5, 4, 3, 2, 1], .08), "charon": (i_organ, 156, GR, [0, 2, 1], .3)}
def note(r, h, step, d, up=1.0): f, base, sc, _, _ = WHO[h]; o, s = divmod(step, 7); x = f(r, base * up * 2 ** ((sc[s] + 12 * o) / 12), d); return x / (np.abs(x).max() + 1e-9)

# ---- what each kind of ability does with its champion's instrument; k shifts it from slot to slot
def ability(kind, h, k, r):
    n = lambda s, d, up=1.0: note(r, h, s + k * 3 % 7, d, up)
    if kind in ("wind", "discus", "swing", "swing_big", "charge"):
        long = {"wind": .5, "discus": .38, "swing": .3, "swing_big": .42, "charge": .5}[kind]; lo = {"wind": 700, "discus": 1100, "swing": 900, "swing_big": 380, "charge": 260}[kind] * (1 + 0.13 * (k % 5))
        return pad(whoosh(r, long, lo * .6, lo * 1.7, 420), .55 * n(0, long * .8), .5 * boom(.3, 120, 60) if kind == "charge" else np.zeros(1))
    if kind == "jump": return pad(.8 * whoosh(r, .25, 400, 1300, 500, .3), .5 * n(2, .22))
    if kind in ("blink",): return pad(.7 * whoosh(r, .3, 3000 - 250 * k, 500, 700, .15), .8 * n(4, .16), late(.8 * n(1, .3), .07))
    if kind in ("ward", "clang"): return pad(.8 * n(0, .5), late(.9 * n(2 if kind == "ward" else 4, .55), .09), .5 * noise(r, .1, 1500, 7000) * np.exp(-T(.1) * 50))
    if kind in ("heal", "spring", "bloom"): return pad(*[late((.6 + .1 * i) * n(s, .45), i * .075) for i, s in enumerate({"heal": (0, 2, 4), "spring": (0, 2, 4, 6, 7), "bloom": (2, 4, 5)}[kind])], .25 * whoosh(r, .5, 1800, 3600, 900))
    if kind in ("song", "chime", "bells"): return pad(*[late(.8 * n(s, dd), at) for s, dd, at in {"song": ((0, .5, 0), (3, .5, .22), (2, .6, .45)), "chime": ((4, .6, 0),), "bells": ((5, .5, 0), (5, .5, .17), (4, .6, .34))}[kind]])
    if kind in ("quake", "land", "stone", "roots", "beat_big", "beat", "thunder"):
        d = {"quake": .8, "land": .35, "stone": .4, "roots": .7, "beat_big": .5, "beat": .28, "thunder": .95}[kind]; t = T(d); hi = {"thunder": 2600, "roots": 900, "stone": 2400}.get(kind, 500); grit = noise(r, d, 40, hi) * np.exp(-t * (3 if kind in ("thunder", "quake", "roots") else 12))
        if kind == "roots": grit *= (np.sin(2 * np.pi * 14 * t) > 0) * .7 + .3
        return pad(boom(d, 130 - 6 * k, 38), .8 * grit, .55 * n(0, min(.5, d)))
    if kind in ("arrow", "chisel", "thorn", "venom", "pluck", "bolt", "zap", "chain"):
        t = T(.22); tip = {"arrow": (300, 2500), "chisel": (3500, 9000), "thorn": (1500, 5000), "venom": (2500, 7000), "pluck": (400, 1500), "bolt": (800, 9000), "zap": (1200, 14000), "chain": (2500, 7000)}[kind]
        x = pad(.7 * noise(r, .22, *tip) * np.exp(-t * (18 if kind in ("bolt", "zap") else 40)), .9 * n(2, .3))
        return pad(x, late(.7 * x, .07), late(.5 * x, .13)) if kind == "chain" else pad(x, late(.4 * whoosh(r, .2, 1500, 700), .02))
    if kind in ("splash", "wave"): d = .55 if kind == "splash" else .85; t = T(d); return pad(noise(r, d, 150, 1500 if kind == "wave" else 3200) * hump(t, d, .25), .5 * boom(.3, 420, 140), .5 * n(0, .4), late(.35 * i_bubble(r, 500 + 60 * k, .15), .16))
    if kind == "rot": return pad(.7 * i_bubble(r, 130, .3), .8 * n(0, .25))
    if kind == "soul": return pad(.6 * whoosh(r, .6, 300, 900, 200), .8 * n(3, .55), late(.5 * n(2, .4), .15))
    if kind == "gaze": t = T(.6); return pad(.5 * chirp(t, 170 + 20 * k, 620) * hump(t, .6, .7), .5 * chirp(t, 178, 640) * hump(t, .6, .7), .7 * n(1, .5))
    if kind == "slither": t = T(.5); return pad(.7 * noise(r, .5, 2500, 9000) * (.5 + .5 * np.sin(2 * np.pi * (16 + k) * t)) * hump(t, .5), .6 * n(0, .35))
    if kind == "vine": t = T(.4); return pad(.6 * noise(r, .4, 500, 3000) * (np.sin(2 * np.pi * 30 * t) > .2) * hump(t, .4), .7 * chirp(t, 260, 620) * env(t, .01, .1), .6 * n(2, .3))
    if kind == "howl": t = T(.8); c = np.cumsum(230 + 260 * np.sin(np.pi * np.clip(t / .8 * 1.1, 0, 1)) + 12 * k) / R; return pad(formant(2 * (c % 1) - 1, [(480, 160, 1), (1000, 200, .6)]) * hump(t, .8, .35), .4 * n(0, .5))
    if kind in ("grunt", "cerberus"): d = .3 if kind == "grunt" else .95; return pad(i_growl(r, 95 if kind == "grunt" else 62, d), .5 * n(0, d * .8), .5 * boom(d, 110, 45))
    if kind == "sheep": t = T(.55); return pad(formant(saw(t * (1 + .015 * np.sin(2 * np.pi * 9 * t)), 330 + 18 * k), [(700, 200, 1), (1900, 300, .6)]) * (.75 + .25 * np.sin(2 * np.pi * 9 * t)) * hump(t, .55, .3), .3 * n(0, .3))
    if kind == "cat": t = T(.34); return pad(.8 * formant(saw(t, 430 + 26 * k + 260 * np.sin(np.pi * np.clip(t / .34, 0, 1))), [(900 + 500 * np.sin(np.pi * .5), 220, 1), (2500, 380, .5)]) * hump(t, .34, .35), .5 * n(1, .3), .3 * whoosh(r, .24, 900, 2600, 500, .3))
    if kind == "owl": return pad(.9 * i_flute(r, 392 + 14 * k, .18), late(i_flute(r, 370 + 14 * k, .4), .24), .3 * n(0, .3))
    if kind == "horn": return pad(i_horn(r, 196 + 12 * k, .85), .6 * n(0, .7))
    if kind == "hit_big": return pad(boom(.35, 150, 50), .6 * noise(r, .2, 100, 1800) * np.exp(-T(.2) * 25), .6 * n(0, .3))
    raise SystemExit("no recipe for " + kind)

KIN = [("quake", "land", "stone", "roots", "beat_big", "beat", "thunder", "hit_big"), ("splash", "wave"), ("wind", "discus", "swing", "swing_big", "charge"), ("arrow", "chisel", "thorn", "venom", "pluck", "bolt", "zap", "chain", "slither"), ("heal", "spring", "bloom"), ("ward", "clang"), ("song", "chime", "bells")]
def fast(x, by): return np.interp(np.arange(int(len(x) / by)) * by, np.arange(len(x)), x)
def again(x, h, v, r):   # the second, third, fourth time one champion makes the same kind of sound it goes to another rhythm: an ear follows that before it follows the pitch
    t = np.arange(len(x)) / R; v = v % 6
    if v == 1: return pad(.55 * fast(x, 1.5) * np.exp(-np.arange(int(len(x) / 1.5)) / R * 9), late(x, .12))                                  # da-DUM
    if v == 2: return pad(x * np.exp(-t * 4), late(.6 * fast(x, 1.45), .15), late(.4 * fast(x, 2.0), .28))                                       # away it goes, up
    if v == 3: return pad(fast(x, .7), .45 * whoosh(r, .7, 1400, 300, 500, .3), late(.4 * note(r, h, 7, .4), .1))                              # long and deep, with a high note over it
    if v == 4: return pad(1.2 * x * np.exp(-t * 14), .8 * note(r, h, 5, .3), late(.5 * note(r, h, 8, .3), .07))                                # short, bright
    if v == 5: return pad(x * (.45 + .55 * (np.sin(2 * np.pi * 11 * t) > 0)), late(.5 * note(r, h, 3, .35), .2))                               # a rattle
    return x

# ---- the weapon through the air: seconds, from, to, width, how much of the champion's instrument, what else
SWING = {"dionysus": (.28, 700, 2400, 500, .5), "caeneus": (.26, 1100, 3200, 380, .5), "gilgamesh": (.34, 520, 2000, 420, .5), "enkidu": (.24, 260, 900, 380, .55), "cu_chulainn": (.2, 1500, 4000, 300, .5), "riastrad": (.34, 260, 1300, 700, .55), "arthur": (.32, 620, 2300, 380, .5), "galahad": (.3, 900, 2900, 420, .5), "lancelot": (.22, 1500, 4200, 300, .5), "mordred": (.27, 500, 2600, 650, .55), "gawain": (.4, 240, 1000, 420, .5), "bastet": (.12, 2400, 6600, 520, .45), "fafnir": (.4, 260, 1200, 500, .5), "xiuhtecuhtli": (.3, 380, 1700, 700, .5), "itzpapalotl": (.18, 2600, 6200, 600, .5), "lilith": (.2, 1100, 3400, 800, .5), "ek_chuah": (.24, 900, 2700, 260, .5), "asag": (.46, 120, 340, 180, .5), "geb": (.35, 300, 850, 300, .5), "dullahan": (.26, 1500, 4800, 260, .4), "raijin": (.22, 700, 1500, 300, .8), "xochipilli": (.3, 1500, 2600, 700, .7), "wukong": (.24, 500, 1500, 180, .5), "hades": (.36, 380, 800, 260, .55), "poseidon": (.36, 500, 900, 500, .6), "achilles": (.2, 1300, 3200, 350, .5), "polyphemus": (.5, 170, 420, 160, .45), "camazotz": (.16, 2400, 4200, 900, .35),
 "patroclus": (.22, 1700, 3600, 350, .5), "hou_yi": (.3, 420, 1200, 120, .55), "ne_zha": (.24, 900, 2600, 1100, .5), "set": (.32, 650, 1300, 900, .4), "horus": (.27, 1000, 2100, 420, .5), "loki": (.13, 3200, 5600, 700, .5), "thor": (.4, 260, 700, 200, .4), "eitri": (.42, 210, 560, 260, .5), "uriel": (.3, 420, 1900, 800, .5), "itztlacoliuhqui": (.34, 1900, 5200, 420, .55), "heimdall": (.34, 800, 2400, 160, .5)}
def swing(h, r, last):
    d, a, b, w, m = SWING[h]; g = 1.45 if last else 1.0; x = pad(whoosh(r, d * g, a / g, b / g, w), m * (.9 if last else .5) * note(r, h, 0, d * g * 1.1))
    if h == "loki" and not last: x = pad(x, late(whoosh(r, d, b, a, w), .06))
    if h == "camazotz": x = pad(x, late(.8 * whoosh(r, d, a * 1.2, b, w), .035), late(.6 * whoosh(r, d, a * .9, b, w), .07))
    return pad(x, .6 * boom(.35, 140, 50), late(.5 * note(r, h, 4, .3), .05)) if last else x

# ---- what it lands with
def hit(k, r):
    t = T(.3); nz = lambda lo, hi, dec: noise(r, .3, lo, hi) * np.exp(-t * dec); thud = lambda f, dec=16: chirp(t, f, f * .45, .4) * np.exp(-t * dec)
    return {"spear": lambda: pad(nz(1800, 6000, 60), .8 * thud(210), .35 * i_metal(r, 620, .25)), "blunt": lambda: pad(1.2 * thud(120, 11), .8 * nz(80, 900, 26)), "staff": lambda: pad(.9 * i_wood(r, 240, .3), .6 * thud(170)),
     "blade": lambda: pad(nz(3000, 9000, 24), .5 * i_metal(r, 900, .3), .5 * thud(180)), "knife": lambda: pad(nz(4500, 12000, 45), late(.6 * nz(3500, 9000, 50), .03), .3 * thud(260)), "claw": lambda: pad(*[late((1 - .2 * i) * nz(1500, 5000, 55), i * .03) for i in range(3)], .4 * thud(230)),
     "zap": lambda: pad(i_spark(r, 180, .28), .6 * thud(320, 22)), "fire": lambda: pad(1.1 * nz(300, 2200, 11), .6 * thud(150)), "water": lambda: pad(nz(200, 2600, 14), .7 * i_bubble(r, 340, .22)), "arrow": lambda: pad(.9 * thud(330, 30), .8 * nz(500, 2500, 50), .3 * np.sin(2 * np.pi * 62 * t) * np.exp(-t * 12)),
     "bite": lambda: pad(i_bone(r, 210, .2), late(.9 * nz(300, 1200, 45), .06), .4 * thud(330)), "glass": lambda: pad(.8 * i_glass(r, 900, .3), .7 * nz(5000, 13000, 30)), "petal": lambda: pad(.8 * nz(1200, 3800, 35), .5 * np.sin(2 * np.pi * 780 * t) * np.exp(-t * 26)), "bone": lambda: pad(i_bone(r, 300, .3), .5 * i_bone(r, 410, .2), .5 * thud(150)),
     "silk": lambda: pad(i_pizz(r, 196, .3), .5 * nz(600, 1800, 40)), "note": lambda: pad(.8 * i_harp(r, 523, .3), .5 * i_harp(r, 784, .3), .3 * thud(260)), "ring": lambda: pad(i_metal(r, 1250, .3), .5 * thud(220)), "light": lambda: pad(.7 * i_shine(r, 520, .28), .7 * thud(240), .4 * nz(2500, 8000, 40)),
     "stone": lambda: pad(1.1 * thud(100, 10), nz(150, 1600, 18), late(.5 * nz(300, 2500, 40), .06)), "ink": lambda: pad(.9 * i_bubble(r, 190, .25), .7 * nz(300, 1100, 25))}[k]()
HITS = "spear blunt staff blade knife claw zap fire water arrow bite glass petal bone silk note ring light stone ink".split()

def ult(h, r):   # a deep breath, the champion's theme, and a last note that stays
    _, _, _, theme, beat = WHO[h]; x = [.8 * boom(1.0, 105, 34), .35 * whoosh(r, .8, 300, 1600, 500, .7)]
    for i, s in enumerate(theme):
        end = i == len(theme) - 1; d = .95 if end else beat * 1.9; x.append(late(.85 * note(r, h, s, d), .08 + i * beat))
        if end: x.append(late(.55 * note(r, h, s, d, .5), .08 + i * beat))
    return pad(*x)

# ---- what belongs to nobody: the match, the menus and the stands
def notes(play, r, seq, d=.6): return pad(*[late(play(r, f, dd if dd else d), at) for f, at, dd in seq])   # (pitch, when, how long or 0)
def crowd(r, d, many, lo, hi, vowels, bend=0.0, spread=0.0):   # many throats, each with its own pitch, moment and vowel
    x = np.zeros(int(R * d))
    for _ in range(many):
        dd = min(d, r.uniform(.35, 1.0) * (d if spread == 0 else .5)); a = int(r.uniform(0, max(.01, spread * (d - dd) + .12)) * R); t = T(dd); f = r.uniform(lo, hi); u = t / dd
        v = saw(np.cumsum(1 + bend * u + .02 * np.sin(2 * np.pi * r.uniform(4, 7) * t)) / R, f) + .25 * r.standard_normal(len(t)); F = vowels[r.integers(len(vowels))]; k = r.uniform(.92, 1.12)
        v = formant(v, [(F[0] * k, 110, 1), (F[1] * k, 150, .55), (2700 * k, 320, .16)]) * hump(t, dd, .35) * r.uniform(.4, 1); m = min(len(v), len(x) - a); x[a:a + m] += v[:m]
    return x / np.abs(x).max()
def claps(r, d, many):
    x = np.zeros(int(R * d))
    for _ in range(many):
        y = noise(r, .05, 700, 3200) * np.exp(-T(.05) * r.uniform(70, 130)) * r.uniform(.2, 1); a = int(r.beta(1.4, 2.4) * (len(x) - len(y))); x[a:a + len(y)] += y
    return x / np.abs(x).max()
AH, OH, EH = (760, 1180), (470, 860), (560, 1750)
def bed(r):   # the stands between the great moments: it ends where it begins, so it can go round and round
    d, f = 9.0, 1.0; x = .8 * crowd(r, d + f, 150, 95, 230, [OH, AH, EH], 0, 1.0) + .5 * noise(r, d + f, 220, 900); n = int(R * f); k = np.linspace(0, 1, n)
    x[:n] = x[:n] * np.sqrt(k) + x[-n:] * np.sqrt(1 - k); return x[:-n]
COMMON = {
    "count": (lambda r: pad(i_drum(r, 98, .5), .5 * i_wood(r, 392, .4), .3 * boom(.4, 90, 45)), .24),
    "fight": (lambda r: pad(.8 * i_gong(r, 147, 1.7), .8 * i_drum(r, 73, .7), late(.55 * i_brass(r, 294, .8), .03), late(.4 * i_brass(r, 440, .75), .05)), .32),
    "horn": (lambda r: pad(i_horn(r, 147, 1.3), .7 * i_brass(r, 147, 1.3), .5 * i_horn(r, 220, 1.3), .4 * boom(1.0, 80, 36)), .28),
    "win": (lambda r: pad(notes(i_brass, r, [(294, 0, .3), (370, .17, .3), (440, .34, .35), (587, .52, 1.5)]), .6 * notes(i_harp, r, [(587, .52, 1.4), (740, .6, 1.3), (880, .68, 1.2)]), late(.6 * i_drum(r, 73, .8), .52), late(.4 * i_choir(r, 294, 1.4), .5)), .28),
    "lose": (lambda r: pad(notes(i_horn, r, [(294, 0, .55), (262, .32, .6), (220, .66, 1.5)]), .5 * notes(i_choir, r, [(147, .6, 1.5)]), late(.5 * i_drum(r, 65, .8), .66)), .25),
    "altar_good": (lambda r: pad(notes(i_harp, r, [(587, 0, .8), (880, .12, .9), (1175, .24, 1.1)]), .5 * notes(i_bowl, r, [(587, .24, 1.2)]), .35 * late(i_choir(r, 440, .9), .1)), .25),
    "altar_bad": (lambda r: pad(notes(i_horn, r, [(294, 0, .4), (233, .2, .8)]), .5 * i_drum(r, 82, .6), late(.4 * i_bowl(r, 233, 1.0), .2)), .24),
    "kill": (lambda r: pad(i_bowl(r, 880, .7), late(.9 * i_bowl(r, 1319, .8), .07), .7 * i_drum(r, 110, .35), .25 * noise(r, .2, 2500, 7000) * np.exp(-T(.2) * 40)), .24),
    "death": (lambda r: pad(boom(.7, 210, 45), .5 * i_choir(r, 165, .8), .6 * noise(r, .5, 150, 900) * np.exp(-T(.5) * 9)), .24),
    "heal": (lambda r: pad(notes(i_harp, r, [(784, 0, .5), (1175, .06, .5)]), .35 * i_flute(r, 784, .4)), .17),
    "ward": (lambda r: pad(i_bowl(r, 440, .6), .5 * i_glass(r, 440, .5), .4 * whoosh(r, .35, 500, 1500, 300)), .2),
    "chime": (lambda r: pad(i_bowl(r, 1047, .8), .4 * i_glass(r, 784, .6)), .18),
    "tick": (lambda r: i_wood(r, 1245, .12), .15),
    "click": (lambda r: pad(i_wood(r, 740, .14), .5 * i_drum(r, 220, .1)), .15),
    "hover": (lambda r: i_wood(r, 988, .07), .08),
    "jump": (lambda r: pad(whoosh(r, .22, 300, 900, 350, .3), .3 * boom(.15, 140, 80)), .16),
    "land": (lambda r: pad(boom(.25, 130, 50), .6 * noise(r, .2, 200, 1400) * np.exp(-T(.2) * 28)), .2),
    "crowd_bed": (bed, .16),
    "crowd_cheer": (lambda r: pad(crowd(r, 2.4, 130, 170, 420, [AH, EH, AH], .12), .55 * claps(r, 2.4, 260), .35 * noise(r, 2.4, 500, 2600) * hump(T(2.4), 2.4, .25)), .26),
    "crowd_roar": (lambda r: pad(crowd(r, 3.8, 210, 150, 460, [AH, EH], .16, .3), .7 * claps(r, 3.8, 700), .4 * noise(r, 3.8, 500, 2600) * hump(T(3.8), 3.8, .3)), .3),
    "crowd_gasp": (lambda r: pad(crowd(r, 1.5, 120, 130, 300, [OH], -.22), .25 * noise(r, 1.5, 300, 1500) * hump(T(1.5), 1.5, .3)), .24),
}

def ear(x):   # what is left of a sound by the time somebody hears it (the A curve)
    n = len(x) + 4096; f = np.maximum(np.fft.rfftfreq(n, 1 / R), 1) ** 2
    g = 1.2589 * 12194 ** 2 * f ** 2 / ((f + 20.6 ** 2) * np.sqrt((f + 107.7 ** 2) * (f + 737.9 ** 2)) * (f + 12194 ** 2)); return np.fft.irfft(np.fft.rfft(x, n) * g, n)[:len(x)]
def save(name, x, loud):
    x = x - x.mean(); n = int(R * .02)
    if not name.endswith("_bed"): x[-n:] *= np.linspace(1, 0, n); x[:32] *= np.linspace(0, 1, 32)
    top = lambda y: np.sqrt(np.convolve(y * y, np.ones(R // 20) / (R // 20), "same").max()) + 1e-9
    e = top(x); deep = 20 * np.log10(top(ear(x)) / e)   # how much of it an ear gets: about -3 for a flute, -18 for a falling rock
    if deep < -7 and not name.startswith("crowd"):   # small speakers have no bottom: give a deep thump the overtones that say it is there
        d = np.tanh(x / e * 1.6); d = ear(d - d.mean()); x = x + d / top(d) * e * min(.6, (-7 - deep) * .05); e = top(x); deep = 20 * np.log10(top(ear(x)) / e)
    x = np.tanh(x * loud / e * .8 * 10 ** (np.clip((-5 - deep) * .6, -3.5, 5) / 20)) / .95   # as loud as each other to an ear, not just as high
    x = np.clip(x, -.98, .98)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(R), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "4", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-map_metadata", "-1", f"{OUT}/{name}.ogg"], input=(x * 32000).astype("<i2").tobytes(), check=True)
    return name, x

jobs = dict(COMMON)
for h in SWING: jobs[f"swing_{h}"] = (lambda r, h=h: swing(h, r, False), .26); jobs[f"swing_{h}_end"] = (lambda r, h=h: swing(h, r, True), .34)
for k in HITS: jobs[f"hit_{k}"] = (lambda r, k=k: hit(k, r), .3)
for h in WHO: jobs[f"ult_{h}"] = (lambda r, h=h: ult(h, r), .36)
jobs["mephisto_paid"] = (lambda r: pad(boom(.4, 170, 50), .8 * i_fiddle(r, 147, .4), late(.8 * i_metal(r, 700, .3), .05), .5 * i_fire(r, 200, .4)), .3)
p = subprocess.run(["godot", "--headless", "--script", "res://tools/sound_list.gd"], capture_output=True, text=True, timeout=60)
SL = ["m1", "m2", "space", "q", "e", "r", "ex1", "ex2", "f"]
told = {}   # how often this champion has made this kind of sound already
for n, kind, h, s in re.findall(r"^SOUND (\S+) (\S+) (\S+) (\S+)$", p.stdout, re.M):
    of = next((i for i, l in enumerate(KIN) if kind in l), kind); v = told[h, of] = told.get((h, of), -1) + 1
    jobs[n] = (lambda r, a=(kind, h, SL.index(s) + 3 * n.count("_land")), v=v: again(ability(*a, r), a[1], v, r), .2 if s == "m1" else .27)
os.makedirs(OUT, exist_ok=True)
def one(n): f, loud = jobs[n]; return save(n, f(np.random.default_rng(zlib.crc32(n.encode()))), loud)
with ThreadPoolExecutor(4) as ex: made = dict(ex.map(one, [n for n in jobs if only in n]))
if not only:
    for f in os.listdir(OUT):
        if f.split(".")[0] not in jobs: os.remove(f"{OUT}/{f}")   # sounds of abilities that are gone
# nobody listens here, so compare how the energy sits over pitch and time
def shape(x):
    out = [np.log(len(x) / R) * 4]; x = x[:R]
    for a in np.array_split(x, 10): f = np.abs(np.fft.rfft(a, 4096)) ** 2; out += [np.log10(f[int(lo):int(hi)].sum() + 1e-3) for lo, hi in zip(np.geomspace(6, 1500, 17)[:-1], np.geomspace(6, 1500, 17)[1:] + 1)]
    v = np.array(out); v -= v.mean(); return v / (np.linalg.norm(v) + 1e-9)
S = {n: shape(x) for n, x in made.items() if n not in COMMON}
for group in ["ult_", "hit_", "swing_", "_m1", ""]:
    ns = [n for n in S if group in n]
    if len(ns) < 2: continue
    M = np.array([S[n] for n in ns]); C = M @ M.T - 2 * np.eye(len(ns)); i, j = np.unravel_index(C.argmax(), C.shape); print(f"{group or 'all':7} {len(ns):4} sounds, closest pair {ns[i]} / {ns[j]} {C[i, j]:.3f}, pairs above 0.97: {(C > .97).sum() // 2}", "" if not group or len(ns) > 60 else [f"{ns[a]}/{ns[b]}" for a, b in np.argwhere(np.triu(C) > .97)])
