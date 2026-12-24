#!/usr/bin/env python3
"""Writes the placeholder music in art/music. Every track loops. Notes are picked by rule from old Greek modes and a
five-note scale, so nothing is taken from a real piece. python3 tools/make_music.py [name ...]"""
import os, subprocess, sys, numpy as np
R = 44100
rng = np.random.default_rng(5)

class Track:
    def __init__(s, bpm, bars, beats=4):
        s.beat = 60 / bpm; s.n = int(R * s.beat * bars * beats); s.a = np.zeros((s.n, 2)); s.bars, s.beats = bars, beats
    def put(s, beat, w, vol=1.0, pan=0.0):   # tails wrap round to the start, so the loop has no seam
        i = np.arange(len(w)) + int(beat * s.beat * R)
        np.add.at(s.a, i % s.n, np.outer(w * vol, [np.sqrt((1 - pan) / 2), np.sqrt((1 + pan) / 2)]))
    def room(s, amount=0.25, secs=1.6):      # a stone hall
        k = int(R * secs); t = np.arange(k) / R
        out = np.empty_like(s.a)
        for c in (0, 1):
            ir = rng.standard_normal(k) * np.exp(-t * 4.2 / secs); ir = np.convolve(ir, np.ones(12) / 12, "same"); ir /= np.sqrt((ir ** 2).sum())
            out[:, c] = np.fft.irfft(np.fft.rfft(s.a[:, c]) * np.fft.rfft(ir, s.n), s.n)
        s.a += out * amount
    def save(s, name, loud=0.13):
        a = s.a / np.sqrt((s.a ** 2).mean()) * loud; a = np.tanh(a * 1.1) / 1.1
        here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "art", "music", name + ".ogg")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(R), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", here], input=(np.clip(a, -1, 1) * 32000).astype("<i2").tobytes(), check=True)
        print(name, round(s.n / R, 1), "s")

def T(secs): return np.arange(int(R * secs)) / R
def hz(m): return 440 * 2 ** ((m - 69) / 12)
def soft(w, k): return np.convolve(w, np.ones(k) / k, "same")
def lyre(m, secs=2.2, bright=1.0):
    t = T(secs); f = hz(m)
    w = sum(np.sin(2 * np.pi * f * h * (1 + 0.0004 * h * h) * t) * np.exp(-t * (1.6 + 1.3 * h)) * bright ** h / h for h in range(1, 9))
    return w * np.minimum(1, t * 600)
def bass(m, secs=0.9): t = T(secs); f = hz(m); return (np.sin(2 * np.pi * f * t) + 0.45 * np.sin(4 * np.pi * f * t) + 0.2 * np.sin(6 * np.pi * f * t)) * np.exp(-t * 4) * np.minimum(1, t * 300)
def drum(f=70, secs=0.6, snap=0.3): t = T(secs); return np.sin(2 * np.pi * (f * t + f * 0.9 * (1 - np.exp(-t * 28)) / 28)) * np.exp(-t * 8) + snap * soft(rng.standard_normal(len(t)), 6) * np.exp(-t * 45)
def log(m): t = T(0.4); f = hz(m); return (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.72 * t) * np.exp(-t * 20)) * np.exp(-t * 14) * np.minimum(1, t * 900)
def rattle(secs=0.12): t = T(secs); w = rng.standard_normal(len(t)); return (w - soft(w, 5)) * np.exp(-t * 30) * np.minimum(1, t * 200)
def flute(m, secs, breath=0.12):
    t = T(secs + 0.15); f = hz(m); env = np.minimum(1, t * 9) * np.clip((secs + 0.15 - t) * 7, 0, 1); v = 0.006 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 2)
    p = 2 * np.pi * f * np.cumsum(1 + v) / R
    return (np.sin(p) + 0.22 * np.sin(2 * p) + 0.08 * np.sin(3 * p) + breath * soft(rng.standard_normal(len(t)), 9)) * env
def choir(m, secs):
    t = T(secs + 1.0); w = np.zeros(len(t))
    for d in (-0.07, 0.0, 0.08):
        f = hz(m + d); ph = rng.random() * 6
        for h in range(1, 12): w += np.sin(2 * np.pi * f * h * t + ph * h) / h * np.exp(-((f * h - 620) / 520) ** 2)
    return w * np.minimum(1, t / 0.9) * np.clip((secs + 1.0 - t) / 1.0, 0, 1)

DORIAN = [0, 1, 3, 5, 7, 8, 10]      # what the Greeks called Dorian: dark, falling
MIXO = [0, 2, 4, 5, 7, 9, 10]
FIVE = [0, 3, 5, 7, 10]
def note(root, scale, i): return root + 12 * (i // len(scale)) + scale[i % len(scale)]
def tune(n, lo, hi, start=4):        # a line that mostly steps, sometimes leaps, and comes home
    x = start; out = []
    for i in range(n):
        x += rng.choice([-2, -1, -1, 1, 1, 2, 3, -3], p=[.1, .22, .16, .2, .14, .08, .05, .05]); x = min(hi, max(lo, x)); out.append(x)
    out[-1] = 0 if lo <= 0 else lo
    return out

def title():
    k = Track(76, 16); chords = [0, 5, 3, 4, 0, 2, 3, 0]
    a, b = tune(8, 2, 9), tune(8, 2, 9)
    for bar in range(16):
        c = chords[bar // 2]
        if bar % 2 == 0:
            for j, d in enumerate((0, 2, 4)): k.put(bar * 4, choir(note(45, DORIAN, c + d), 8 * k.beat - 0.6), 0.05, (j - 1) * 0.5)
        for j, d in enumerate([0, 4, 7, 9, 11, 9, 7, 4]): k.put(bar * 4 + j / 2, lyre(note(45, DORIAN, c + d)), 0.16 + 0.05 * (j == 0), -0.35)
        line = (a, a, b, a)[bar // 4]
        for j in range(2):
            if bar >= 4: k.put(bar * 4 + j * 2 + (0.5 if j and bar % 2 else 0), flute(note(57, DORIAN, line[(bar % 4) * 2 + j]), 1.7 * k.beat), 0.17, 0.25)
        if bar % 4 == 0: k.put(bar * 4, drum(48, 1.4, 0.05), 0.7)
    k.room(0.5, 2.6); k.save("title", 0.11)

def olympus():
    k = Track(116, 24); roots = [0, 0, 5, 4, 0, 0, 6, 4]
    hook = tune(8, 0, 9, 7); reply = tune(8, 0, 9, 4)
    for bar in range(24):
        c = roots[bar // 1 % 8]; b = bar * 4; full = bar >= 8
        for j, d in enumerate([0, 0, 7, 0, 4, 0, 7, 4]): k.put(b + j / 2, bass(note(38, DORIAN, c) + (12 if d == 7 else 0) if d in (0, 7) else note(38, DORIAN, c + 4)), 0.5)
        for x, f, v in [(0, 62, 1.0), (1.5, 62, .55), (2, 95, .7), (3, 62, .8), (3.5, 95, .45)]: k.put(b + x, drum(f, 0.5, 0.35), v * 0.75)
        for x in range(8): k.put(b + x / 2, rattle(), 0.12 if x % 2 else 0.06, 0.4)
        for j in range(8):
            if (j * 3) % 8 < (3 if not full else 5): k.put(b + j / 2, lyre(note(50, DORIAN, c + [0, 2, 4, 7][j % 4]), 1.0, 1.1), 0.2, -0.45)
        if full:
            line = hook if (bar // 2) % 2 == 0 else reply
            for j in range(4): k.put(b + j + (0.5 if j == 3 else 0), flute(note(62, DORIAN, line[(bar % 2) * 4 + j]), 0.8 * k.beat, 0.08), 0.2, 0.3)
        if bar % 2 == 0 and bar >= 16:
            for d in (0, 4): k.put(b, choir(note(50, DORIAN, c + d), 7 * k.beat), 0.045, 0.4 - d * 0.2)
    k.room(0.22, 1.3); k.save("olympus")

def xibalba():
    k = Track(104, 24); pat = [[0, 3, 1, 3, 2, 0, 3, 1], [0, 2, 1, 0, 3, 1, 2, 0]]
    a, b2 = tune(8, 0, 8), tune(8, 0, 8)
    for bar in range(24):
        b = bar * 4
        for j in range(16):
            i = pat[bar // 2 % 2][j % 8]
            if (j * 5 + bar) % 16 < 11: k.put(b + j / 4, log(note(50, FIVE, i)), 0.42 if j % 4 == 0 else 0.24, -0.3 if i % 2 else 0.3)
        for x, f, v in [(0, 55, 1.0), (0.75, 80, .5), (2, 55, .85), (2.75, 80, .5), (3.25, 80, .4)]: k.put(b + x, drum(f, 0.7, 0.15), v * 0.8)
        for x in range(4): k.put(b + x + 0.5, rattle(0.22), 0.16, 0.5)
        if bar % 4 == 0: k.put(b, choir(38, 15 * k.beat), 0.07); k.put(b, choir(45, 15 * k.beat), 0.04)
        if bar % 8 >= 4:
            line = a if bar < 12 else b2
            for j in range(2): k.put(b + j * 2, flute(note(62, FIVE, line[(bar % 4) * 2 + j]), 1.6 * k.beat, 0.35), 0.2, -0.2 + 0.4 * j)
    k.room(0.35, 2.0); k.save("xibalba")

def asphodel():
    k = Track(92, 20); roots = [0, 0, 3, 1, 5]
    a = tune(10, 2, 10)
    for bar in range(20):
        b = bar * 4; c = roots[bar // 2 % 5]
        if bar % 2 == 0:
            for j, d in enumerate((0, 2, 4)): k.put(b, choir(note(41, DORIAN, c + d), 8 * k.beat - 0.4), 0.06, (j - 1) * 0.6)
        for x, v in [(0, 1.0), (1.5, .5), (2.5, .7)]: k.put(b + x, drum(46, 0.9, 0.1), v * 0.8)
        for x in range(4): k.put(b + x, bass(note(29, DORIAN, c) + 12), 0.3)
        for j, d in enumerate([0, 4, 2, 7, 4, 9]): k.put(b + j * 2 / 3, lyre(note(53, DORIAN, c + d), 1.8, 0.8), 0.17, 0.5 - 0.2 * j)
        if bar >= 10: k.put(b, flute(note(65, DORIAN, a[bar - 10]), 3.2 * k.beat, 0.2), 0.15, 0.1)
    k.room(0.55, 2.8); k.save("asphodel", 0.12)

def egypt():       # slow frame drums, a reed pipe and a harp, in the scale with the wide step
    k = Track(100, 24); HIJAZ = [0, 1, 4, 5, 7, 8, 10]; roots = [0, 0, 1, 0, 3, 3, 1, 0]
    a, b2 = tune(8, 0, 8), tune(8, 2, 9)
    for bar in range(24):
        b = bar * 4; c = roots[bar % 8]
        for x, f, v in [(0, 58, 1.0), (1, 120, .4), (1.5, 120, .5), (2, 58, .8), (3, 120, .6), (3.5, 120, .3)]: k.put(b + x, drum(f, 0.6, 0.25), v * 0.8)
        for x in range(8): k.put(b + x / 2, rattle(0.09), 0.13 if x % 2 else 0.05, 0.45)
        for x in (0, 1.5, 2.5): k.put(b + x, bass(note(38, HIJAZ, c)), 0.42)
        for j, d in enumerate([0, 2, 4, 7, 4, 2]): k.put(b + j * 2 / 3, lyre(note(50, HIJAZ, c + d), 1.4, 0.9), 0.17, -0.4)
        if bar % 8 >= 2:
            line = a if (bar // 4) % 2 == 0 else b2
            for j in range(2): k.put(b + j * 2 + 0.25 * (bar % 2), flute(note(62, HIJAZ, line[(bar % 4) * 2 + j]), 1.5 * k.beat, 0.28), 0.2, 0.3)
        if bar % 4 == 0: k.put(b, choir(38, 15 * k.beat), 0.06)
    k.room(0.4, 2.2); k.save("egypt")

def moon():        # a plucked five-note tune over still, wide chords
    k = Track(88, 24); PENTA = [0, 2, 4, 7, 9]; roots = [0, 3, 0, 4]
    a, b2 = tune(16, 2, 11, 5), tune(16, 2, 11, 7)
    for bar in range(24):
        b = bar * 4; c = roots[bar // 2 % 4]
        if bar % 2 == 0:
            for j, d in enumerate((0, 2, 4)): k.put(b, choir(note(43, PENTA, c + d), 8 * k.beat - 0.4), 0.05, (j - 1) * 0.6)
            k.put(b, drum(50, 1.2, 0.05), 0.7)
        k.put(b + 2, drum(74, 0.7, 0.1), 0.35); k.put(b, bass(note(43, PENTA, c), 1.6), 0.35)
        for j in range(8):
            if (j * 5 + bar) % 8 < 4: k.put(b + j / 2, lyre(note(55, PENTA, c + [0, 2, 4, 5][j % 4]), 2.0, 0.7), 0.11, 0.5)
        line = a if (bar // 4) % 2 == 0 else b2
        for j in range(4):
            if (j + bar) % 5: k.put(b + j + (0.5 if j == 3 else 0), lyre(note(67, PENTA, line[(bar % 4) * 4 + j]), 2.4, 1.15), 0.2, -0.3)
        if bar >= 12 and bar % 2 == 0: k.put(b + 1, flute(note(67, PENTA, line[(bar % 4) * 4]), 4 * k.beat, 0.18), 0.12, 0.1)
    k.room(0.6, 3.0); k.save("moon", 0.12)

def norse():       # a war drum, a low drone and a horn that answers itself
    k = Track(84, 24); AEOL = [0, 2, 3, 5, 7, 8, 10]; roots = [0, 0, 5, 6]
    a, b2 = tune(8, 0, 7), tune(8, 2, 9)
    for bar in range(24):
        b = bar * 4; c = roots[bar // 2 % 4]
        for x, f, v in [(0, 48, 1.0), (1.5, 62, .45), (2, 48, .8), (3, 62, .5), (3.5, 62, .35)]: k.put(b + x, drum(f, 0.9, 0.2), v * 0.85)
        if bar % 2 == 0:
            for j, m in enumerate((note(38, AEOL, c), note(38, AEOL, c + 4), note(50, AEOL, c + 2))): k.put(b, choir(m, 8 * k.beat - 0.4), 0.06, (j - 1) * 0.5)
        for x in (0, 1.5, 3): k.put(b + x, bass(note(38, AEOL, c), 1.3), 0.36)
        for j, d in enumerate([0, 4, 7, 4]): k.put(b + j + 0.5, lyre(note(50, AEOL, c + d), 1.8, 0.75), 0.13, 0.4)
        if bar % 8 >= 4:
            line = a if bar < 12 else b2
            for j in range(2):
                n = note(57, AEOL, line[(bar % 4) * 2 + j]); k.put(b + j * 2, flute(n, 1.7 * k.beat, 0.1) + 0.5 * flute(n - 12, 1.7 * k.beat, 0.1), 0.17, -0.3 + 0.6 * j)
    k.room(0.5, 2.6); k.save("norse")

def overtime():
    k = Track(148, 8)
    for bar in range(8):
        b = bar * 4
        for x in range(8): k.put(b + x / 2, drum(60 if x % 4 else 50, 0.35, 0.4), 1.0 if x % 2 == 0 else 0.6); k.put(b + x / 2 + 0.25, rattle(), 0.16, 0.4)
        for x in range(8): k.put(b + x / 2, bass(38 + [0, 0, 1, 0, 0, 0, 3, 1][x], 0.4), 0.5)
        for j, d in enumerate([0, 1]): k.put(b, choir(50 + [0, 1, 3, 1][bar // 2] + d * 7, 3.4 * k.beat), 0.06, 0.6 - 1.2 * j)
    k.room(0.2, 1.0); k.save("overtime", 0.15)

ALL = [title, olympus, xibalba, asphodel, egypt, moon, norse, overtime]
for f in ALL:
    if len(sys.argv) < 2 or f.__name__ in sys.argv[1:]: f()
