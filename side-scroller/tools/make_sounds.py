#!/usr/bin/env python3
"""Makes every sound and tune in sounds/ from scratch with numpy.
Run from side-scroller/:  python3 tools/make_sounds.py [music|fx]"""
import numpy as np, subprocess, sys, os, wave
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "sounds")
rng = np.random.default_rng(7)


def t(d): return np.arange(int(d * SR)) / SR
def env(n, a, r):
    e = np.ones(n); a = max(1, int(a * SR)); e[:a] = np.linspace(0, 1, a)
    return e * np.exp(-np.arange(n) / SR / r)
def noise(d): return rng.uniform(-1, 1, int(d * SR))
def lp(x, f):
    """One-pole low-pass done in the frequency domain; f may be a number."""
    X = np.fft.rfft(x); fr = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(X / (1 + (fr / f) ** 2), len(x))
def bp(x, lo, hi): return lp(x, hi) - lp(x, lo)
def sweep(d, f0, f1, k=1.0):
    x = t(d); f = f0 + (f1 - f0) * (x / d) ** k
    return np.sin(2 * np.pi * np.cumsum(f) / SR)
def bell(d, f, parts=((1, 1), (2.76, .5), (5.4, .25), (8.9, .12)), r=.5):
    x = t(d); return sum(a * np.sin(2 * np.pi * f * p * x) * np.exp(-x / (r / p ** .6)) for p, a in parts)


def pluck(f, d=2.5, bright=0.5, damp=0.996):
    """A lyre string (Karplus-Strong), filtered in blocks so it runs fast."""
    n = max(2, int(SR / f)); N = int(d * SR)
    buf = rng.uniform(-1, 1, n)
    for _ in range(int((1 - bright) * 6) + 1): buf = (buf + np.roll(buf, 1)) / 2
    out = np.empty(N + n); i = 0
    while i < N:
        out[i:i + n] = buf; i += n
        buf = damp * (0.5 * buf + 0.5 * np.roll(buf, 1))
    return out[:N] * np.exp(-t(d) * 0.6)


def save(name, x, vol=0.8, ogg=False):
    x = np.asarray(x, float); x = x / (np.abs(x).max() + 1e-9) * vol
    if not ogg:
        k = min(200, len(x) // 4)
        x[-k:] *= np.linspace(1, 0, k) if x.ndim == 1 else np.linspace(1, 0, k)[:, None]
    p = os.path.join(OUT, name + ".wav")
    with wave.open(p, "wb") as w:
        w.setnchannels(1 if x.ndim == 1 else 2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())
    if ogg:
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p, "-c:a", "libvorbis", "-q:a", "4", p[:-4] + ".ogg"], check=True)
        os.remove(p)


def mix(*parts):
    n = max(int(o * SR) + len(x) for o, x in parts); out = np.zeros(n)
    for o, x in parts: i = int(o * SR); out[i:i + len(x)] += x
    return out


def fx():
    def nz(d, lo, hi, r, a=.002): return bp(noise(d), lo, hi) * env(int(d * SR), a, r)
    save("swing", nz(.16, 900, 5200, .045, .012) * 1.0 + .2 * sweep(.16, 700, 300) * env(int(.16 * SR), .01, .04), .55)
    save("hit", mix((0, nz(.2, 200, 2600, .035)), (0, .9 * sweep(.2, 260, 70) * env(int(.2 * SR), .001, .06))), .8)
    save("clink", bell(.5, 1750, r=.16) + .3 * nz(.5, 3000, 9000, .02), .55)
    save("jump", sweep(.14, 240, 430) * env(int(.14 * SR), .008, .06) + .5 * nz(.14, 500, 2500, .04), .4)
    save("double", mix((0, pluck(660, .5, .7)), (.05, pluck(990, .5, .7)), (0, .3 * nz(.3, 1500, 7000, .08, .02))), .55)
    save("land", nz(.16, 60, 700, .04) + .6 * sweep(.16, 120, 60) * env(int(.16 * SR), .001, .05), .5)
    save("step", nz(.07, 200, 1800, .015), .35)
    save("dash", nz(.32, 500, 4200, .09, .02) + .25 * sweep(.32, 900, 260) * env(int(.32 * SR), .01, .09), .6)
    save("slam_up", sweep(.2, 200, 520) * env(int(.2 * SR), .02, .1), .4)
    save("slam", mix((0, nz(.7, 40, 900, .13)), (0, 1.4 * sweep(.7, 110, 32) * env(int(.7 * SR), .001, .2))), .95)
    save("throw", nz(.35, 600, 5000, .1, .02) + .4 * np.sin(2 * np.pi * 22 * t(.35)) * bell(.35, 880, r=.2), .6)
    save("catch", bell(.3, 1180, r=.09), .45)
    save("focus", (sweep(.85, 190, 380) + .5 * sweep(.85, 285, 570)) * np.linspace(.1, 1, int(.85 * SR)) * (1 + .3 * np.sin(2 * np.pi * 9 * t(.85))), .4)
    save("heal", mix(*[(i * .055, pluck(f, 1.2, .6)) for i, f in enumerate([392, 494, 587, 784])]), .7)
    save("hurt", mix((0, nz(.35, 150, 2200, .06)), (0, sweep(.35, 420, 90) * env(int(.35 * SR), .001, .1)), (.02, .5 * bell(.35, 311, r=.15))), .85)
    save("die", mix((0, nz(.45, 300, 3000, .09)), (0, .8 * sweep(.45, 600, 80, .5) * env(int(.45 * SR), .002, .12))), .65)
    save("death", mix((0, .9 * sweep(1.6, 300, 50, .6) * env(int(1.6 * SR), .01, .5)), *[(i * .16, pluck(f, 1.6, .4)) for i, f in enumerate([587, 494, 392, 294, 247])]), .85)
    save("coin", mix((0, bell(.25, 2100, r=.07)), (.05, bell(.25, 2800, r=.08))), .35)
    save("shatter", mix(*[(rng.uniform(0, .16), nz(.3, 700, 6000, .03) * rng.uniform(.3, 1)) for _ in range(9)]), .7)
    save("crack", mix((0, nz(.2, 200, 3000, .02)), (.05, nz(.2, 300, 2500, .025))), .7)
    save("secret", mix(*[(i * .09, pluck(f, 1.4, .7)) for i, f in enumerate([440, 554, 659, 880, 1109])]), .6)
    save("power", mix(*[(i * .1, pluck(f, 3, .6) + .4 * bell(3, f * 2, r=1.0)) for i, f in enumerate([220, 330, 440, 554, 659, 880])]), .8)
    save("bench", mix(*[(i * .13, pluck(f, 2.4, .35)) for i, f in enumerate([294, 440, 587])]), .6)
    save("page", nz(.22, 800, 6000, .05, .03), .4)
    save("tick", bell(.08, 900, r=.02), .35)
    save("select", mix((0, pluck(587, .5, .6)), (.05, pluck(880, .5, .6))), .5)
    save("blip", np.sin(2 * np.pi * 330 * t(.05)) * np.hanning(int(.05 * SR)) + .3 * np.sin(2 * np.pi * 660 * t(.05)) * np.hanning(int(.05 * SR)), .5)
    save("ker", sweep(.3, 900, 1500) * env(int(.3 * SR), .03, .1) * (1 + np.sin(2 * np.pi * 40 * t(.3))), .4)
    save("spit", nz(.18, 200, 1500, .04) + sweep(.18, 180, 420) * env(int(.18 * SR), .005, .05), .5)
    save("ready", nz(.25, 1500, 7000, .08, .08), .4)
    save("lunge", nz(.22, 700, 6000, .05, .01), .6)
    save("gate", mix((0, nz(.8, 50, 900, .16)), (0, bell(.8, 130, r=.3))), .85)
    growl = np.sign(np.sin(2 * np.pi * np.cumsum(np.interp(t(1.3), [0, .2, 1.3], [85, 130, 60])) / SR)) * (1 + .5 * np.sin(2 * np.pi * 27 * t(1.3)))
    save("roar", (bp(growl, 90, 900) + .5 * bp(noise(1.3), 200, 1600)) * np.interp(t(1.3), [0, .08, .8, 1.3], [0, 1, .7, 0]), .9)
    save("gallop", mix(*[(i * .13 + d, nz(.12, 50, 600, .025)) for i in range(5) for d in (0, .05)]), .8)
    save("stagger", mix((0, bell(.9, 196, r=.4)), (0, nz(.3, 100, 1500, .06))), .75)
    save("gavel", mix((0, bell(.6, 210, r=.12)), (0, nz(.3, 200, 2500, .02)), (0, sweep(.4, 160, 60) * env(int(.4 * SR), .001, .08))), .9)
    save("unroll", nz(.5, 700, 7000, .16, .05) * (1 + .6 * np.sin(2 * np.pi * 34 * t(.5))), .6)
    save("drum", mix((0, 1.3 * sweep(.6, 150, 62, .4) * env(int(.6 * SR), .001, .16)), (0, .5 * nz(.6, 100, 1500, .025))), .9)
    save("bloom", mix((0, nz(.4, 300, 4500, .07, .01)), (0, .6 * sweep(.4, 180, 420) * env(int(.4 * SR), .005, .08))), .55)
    save("beans", mix(*[(k * .055 + rng.uniform(0, .02), bell(.12, rng.uniform(700, 1300), r=.02)) for k in range(5)]), .6)
    save("ember", nz(.35, 400, 5000, .09, .03), .45)


# ---- Tunes: a lyre, a reed pipe, a drone -------------------------------------

NOTE = dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)
def hz(n):
    s = NOTE[n[0]] + (1 if "#" in n else 0) - (1 if "b" in n else 0)
    return 440 * 2 ** ((s + 12 * (int(n[-1]) + 1) - 69) / 12)


def pad(freqs, d, bright=700):
    x = t(d); y = np.zeros(len(x))
    for f in freqs:
        for det in (-.35, 0, .4):
            ph = rng.uniform(0, 6.28)
            y += np.sin(2 * np.pi * (f + det) * x + ph) + .35 * np.sin(4 * np.pi * (f + det) * x + ph) + .15 * np.sin(6 * np.pi * (f + det) * x)
    a = int(min(1.6, d / 3) * SR); e = np.ones(len(x)); e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2; e[-a:] = e[:a][::-1]
    return lp(y, bright) * e / len(freqs)


def pipe(f, d):
    x = t(d); vib = 1 + .006 * np.sin(2 * np.pi * 5 * x) * np.clip(x * 2 - .5, 0, 1)
    ph = 2 * np.pi * np.cumsum(f * vib) / SR
    y = np.sin(ph) + .25 * np.sin(2 * ph) + .12 * np.sin(3 * ph) + .05 * lp(noise(d), 3000)[:len(x)]
    a = int(.07 * SR); e = np.ones(len(x)); e[:a] = np.linspace(0, 1, a); b = min(len(x) // 2, int(.22 * SR)); e[-b:] *= np.linspace(1, 0, b)
    return y * e


def reverb(x, wet=.35, d=2.6):
    n = int(d * SR); out = []
    for s in (1, 2):
        r = np.random.default_rng(s); ir = r.normal(0, 1, n) * np.exp(-np.arange(n) / SR / (d / 5)); ir = lp(ir, 3500); ir /= np.sqrt((ir ** 2).sum())
        N = len(x) + n; w = np.fft.irfft(np.fft.rfft(x, N) * np.fft.rfft(ir, N), N)
        out.append(w)
    return out


def tune(name, bars, beat, chords, melody, drone, lyre_pat, drums=None, pipe_vol=.5, bright=700, lyre_oct=1, vol=.6):
    """chords: list of note lists, one per bar (4 beats). melody: [(beat, note, beats)]."""
    L = bars * 4 * beat; n = int(L * SR); tail = int(5 * SR); buf = np.zeros(n + tail)
    def add(at, x, v):
        i = int(at * SR)
        if i < n: m = min(len(x), n + tail - i); buf[i:i + m] += x[:m] * v
    for b in range(bars):
        ch = chords[b % len(chords)]
        add(b * 4 * beat, pad([hz(c) for c in ch], 4 * beat + 1.8, bright), .3)
        for k, step in enumerate(lyre_pat):
            if step is None: continue
            f = hz(ch[step % len(ch)]) * 2 ** (step // len(ch) + lyre_oct - 1) * 2
            add((b * 4 + k * 4 / len(lyre_pat)) * beat + rng.uniform(0, .012), pluck(f, 2.6, .45), .30 * rng.uniform(.7, 1))
    if drone: add(0, pad([hz(d) for d in drone], L + 1.5, 260), .35)
    for at, note, d in melody: add(at * beat, pipe(hz(note), d * beat), pipe_vol * .3)
    if drums:
        for b in range(bars):
            for k, c in enumerate(drums):
                at = (b * 4 + k * 4 / len(drums)) * beat
                if c == "D": x = sweep(.35, 130, 48) * env(int(.35 * SR), .001, .1) + .3 * bp(noise(.35), 60, 800) * env(int(.35 * SR), .001, .03); add(at, x, .75)
                if c == "t": add(at, bp(noise(.12), 900, 5000) * env(int(.12 * SR), .001, .025), .32)
                if c == "k": add(at, bell(.15, 420, r=.04), .22)
    wl, wr = reverb(buf)
    N = n + tail
    out = np.stack([buf * .8 + wl[:N] * .5, buf * .8 + wr[:N] * .5], 1)
    out[:tail] += out[n:n + tail]          # wrap the tail so the loop has no seam
    save("music_" + name, out[:n], vol, ogg=True)


def music():
    tune("title", 16, .82, [["D3", "A3", "D4", "F4"], ["Bb2", "F3", "Bb3", "D4"], ["F3", "C4", "F4", "A4"], ["C3", "G3", "C4", "E4"]],
         [(16, "A4", 3), (19, "G4", 1), (20, "F4", 4), (24, "E4", 2), (26, "F4", 1), (27, "G4", 1), (28, "E4", 4), (32, "A4", 2), (34, "C5", 2), (36, "D5", 4), (40, "C5", 1), (41, "A4", 3), (44, "G4", 4), (48, "F4", 2), (50, "E4", 2), (52, "D4", 7)],
         ["D2"], [0, 2, 3, 5, 3, 2, 4, 2], lyre_oct=1)
    tune("asphodel", 20, .95, [["D3", "A3", "E4"], ["D3", "A3", "F4"], ["C3", "G3", "E4"], ["A2", "E3", "C4"], ["Bb2", "F3", "D4"]],
         [(20, "E4", 3), (23, "D4", 1), (24, "C4", 4), (32, "D4", 2), (34, "E4", 2), (36, "A4", 6), (52, "G4", 2), (54, "E4", 2), (56, "D4", 5), (64, "C4", 2), (66, "D4", 6)],
         ["D2", "A2"], [0, None, 1, None, 2, None, 4, None], pipe_vol=.32, bright=500, vol=.5)
    tune("boss", 16, .40, [["D3", "A3", "D4"], ["D3", "A3", "D4"], ["Eb3", "Bb3", "Eb4"], ["C3", "G3", "C4"]],
         [(16, "D5", 2), (18, "Eb5", 1), (19, "D5", 1), (20, "C5", 2), (22, "A4", 2), (24, "Bb4", 3), (27, "A4", 1), (28, "G4", 4), (32, "D5", 1), (33, "D5", 1), (34, "F5", 2), (36, "Eb5", 2), (38, "D5", 2), (40, "C5", 2), (42, "Bb4", 2), (44, "A4", 4), (48, "D5", 3), (51, "C5", 1), (52, "A4", 4), (56, "Bb4", 2), (58, "C5", 2), (60, "D5", 4)],
         ["D2"], [0, 1, 2, 1, 3, 1, 2, 1], drums="D.tkD.tkD.DtD.tt", pipe_vol=.6, bright=1100, vol=.68)
    tune("moon", 16, .78, [["E3", "B3", "E4", "G4"], ["D3", "A3", "D4", "G4"], ["A2", "E3", "A3", "D4"], ["B2", "E3", "B3", "E4"]],
         [(16, "B4", 2), (18, "D5", 1), (19, "E5", 3), (22, "D5", 1), (23, "B4", 1), (24, "A4", 4), (28, "G4", 1.5), (29.5, "A4", .5), (30, "B4", 4), (40, "E5", 2), (42, "G5", 1), (43, "E5", 1), (44, "D5", 3), (47, "B4", 1), (48, "A4", 2), (50, "G4", 1), (51, "E4", 5)],
         ["E2"], [0, 2, 3, 5, None, 4, 3, 2], pipe_vol=.42, bright=650, vol=.52, lyre_oct=2)
    # Sappho was said to have invented the Mixolydian mode, so this is in it.
    tune("lesbos", 16, .74, [["G3", "D4", "G4", "B4"], ["F3", "C4", "F4", "A4"], ["C3", "G3", "E4", "G4"], ["D3", "A3", "D4", "F4"]],
         [(0, "D5", 2), (2, "B4", 1), (3, "C5", 1), (4, "A4", 4), (8, "G4", 2), (10, "A4", 1), (11, "B4", 1), (12, "A4", 4), (24, "E5", 2), (26, "D5", 1), (27, "C5", 1), (28, "D5", 4), (32, "G5", 2), (34, "F5", 1), (35, "D5", 1), (36, "C5", 3), (39, "A4", 1), (40, "B4", 2), (42, "G4", 2), (44, "A4", 3), (52, "F4", 2), (54, "A4", 2), (56, "G4", 6)],
         ["G2"], [0, 1, 2, 4, 3, 2, 5, 2], pipe_vol=.4, bright=800, vol=.52)

    tune("flower", 16, .56, [["D3", "A3", "D4", "F#4"], ["G3", "D4", "G4", "B4"], ["E3", "B3", "E4", "G4"], ["A2", "E3", "A3", "D4"]],
         [(0, "F#5", 1), (1, "E5", 1), (2, "D5", 2), (4, "B4", 3), (7, "D5", 1), (8, "E5", 2), (10, "F#5", 1), (11, "E5", 1), (12, "D5", 4), (24, "B4", 1), (25, "D5", 1), (26, "E5", 2), (28, "A4", 4), (32, "A5", 2), (34, "F#5", 1), (35, "E5", 1), (36, "D5", 2), (38, "B4", 2), (40, "E5", 1.5), (41.5, "D5", .5), (42, "B4", 2), (44, "A4", 4), (52, "D5", 2), (54, "E5", 2), (56, "F#5", 1), (57, "E5", 1), (58, "D5", 5)],
         ["D2"], [0, 2, 3, 2, 5, 3, 2, 4], drums="D..tD.t.D..tD.tt", pipe_vol=.42, bright=750, vol=.52)
    # 120 beats a minute exactly: the dancer in boss_macuil.gd counts by it.
    tune("dance", 16, .5, [["D3", "A3", "D4"], ["D3", "A3", "D4"], ["F3", "C4", "F4"], ["G3", "D4", "G4"]],
         [(8, "D5", 1), (9, "F5", 1), (10, "G5", 1), (11, "F5", 1), (12, "D5", 2), (14, "C5", 2), (16, "A5", 2), (18, "G5", 1), (19, "F5", 1), (20, "G5", 2), (22, "D5", 2), (24, "F5", 1), (25, "G5", 1), (26, "A5", 1), (27, "G5", 1), (28, "F5", 1), (29, "D5", 3), (40, "D5", 1), (41, "D5", 1), (42, "F5", 2), (44, "G5", 3), (47, "F5", 1), (48, "A5", 1), (49, "C6", 1), (50, "A5", 2), (52, "G5", 2), (54, "F5", 2), (56, "D5", 1), (57, "F5", 1), (58, "G5", 2), (60, "D5", 4)],
         ["D2"], [0, 1, 2, 3, 2, 1, 4, 2], drums="D.ttDktkD.ttDkDk", pipe_vol=.6, bright=1100, vol=.68)

    tune("leuke", 16, .86, [["F3", "C4", "F4", "A4"], ["C3", "G3", "E4", "G4"], ["D3", "A3", "D4", "F4"], ["Bb2", "F3", "D4", "F4"]],
         [(0, "C5", 3), (3, "D5", 1), (4, "E5", 2), (6, "C5", 2), (8, "A4", 4), (12, "F4", 1), (13, "G4", 1), (14, "A4", 4), (32, "F5", 3), (35, "E5", 1), (36, "D5", 1), (37, "C5", 3), (40, "D5", 2), (42, "F5", 1), (43, "D5", 1), (44, "C5", 5), (52, "A4", 1), (53, "C5", 1), (54, "D5", 2), (56, "A4", 2), (58, "G4", 1), (59, "F4", 5)],
         ["F2"], [0, 1, 2, 3, 5, 3, 2, 1], pipe_vol=.4, bright=900, vol=.5, lyre_oct=1)

    tune("lethe", 16, 1.05, [["A2", "E3", "C4"], ["F2", "C3", "A3"], ["D3", "A3", "F4"], ["E3", "B3", "E4"]],
         [(8, "E4", 3), (11, "D4", 1), (12, "C4", 4), (24, "A4", 2), (26, "G4", 1), (27, "E4", 1), (28, "D4", 4), (40, "C5", 2), (42, "B4", 2), (44, "A4", 4), (56, "E4", 2), (58, "D4", 2), (60, "C4", 3)],
         ["A2"], [0, None, 2, None, None, 4, None, None], pipe_vol=.3, bright=380, vol=.5)
    tune("lethe_fight", 16, .42, [["A2", "E3", "A3", "C4"], ["F2", "C3", "F3", "A3"], ["D3", "A3", "D4", "F4"], ["E3", "B3", "E4", "G4"]],
         [(0, "A4", 3), (3, "B4", 1), (4, "C5", 4), (8, "D5", 2), (10, "C5", 1), (11, "A4", 1), (12, "B4", 4), (16, "E5", 3), (19, "D5", 1), (20, "C5", 2), (22, "A4", 2), (24, "F5", 2), (26, "E5", 1), (27, "D5", 1), (28, "E5", 4), (32, "A5", 3), (35, "G5", 1), (36, "F5", 2), (38, "C5", 2), (40, "D5", 1), (41, "E5", 1), (42, "F5", 2), (44, "E5", 4), (48, "C5", 2), (50, "B4", 2), (52, "A4", 4), (56, "D5", 2), (58, "C5", 2), (60, "B4", 4)],
         ["A2"], [0, 1, 2, 3, 2, 1, 3, 2], drums="D..tk.D.D..tk.tt", pipe_vol=.55, bright=950, vol=.66)
    # The title tune, come round into the major at last
    # Kurnugi: a flat second and a slow heartbeat, as if from the other side of a door
    tune("kur", 16, .98, [["E3", "B3", "E4"], ["F3", "C4", "F4"], ["E3", "B3", "G4"], ["D3", "A3", "D4"]],
         [(8, "E4", 2), (10, "F4", 1), (11, "E4", 5), (24, "G4", 2), (26, "F4", 1), (27, "E4", 1), (28, "D4", 4), (40, "B4", 3), (43, "A4", 1), (44, "G4", 1), (45, "F4", 1), (46, "E4", 4), (56, "F4", 2), (58, "D4", 1), (59, "E4", 4)],
         ["E2"], [0, None, 1, None, 2, None, 1, None], drums="D.......D.......", pipe_vol=.34, bright=420, vol=.5)
    tune("thread", 16, .8, [["D3", "A3", "D4", "F#4"], ["B2", "F#3", "B3", "D4"], ["G3", "D4", "G4", "B4"], ["A2", "E3", "A3", "C#4"]],
         [(0, "A4", 3), (3, "G4", 1), (4, "F#4", 4), (8, "E4", 2), (10, "F#4", 1), (11, "G4", 1), (12, "E4", 4), (16, "A4", 2), (18, "C#5", 2), (20, "D5", 4), (24, "B4", 1), (25, "A4", 3), (28, "A4", 4), (32, "F#5", 3), (35, "E5", 1), (36, "D5", 4), (40, "B4", 2), (42, "D5", 2), (44, "C#5", 4), (48, "A4", 2), (50, "F#4", 2), (52, "D5", 4), (56, "G4", 2), (58, "E4", 2), (60, "D4", 4)],
         ["D2"], [0, 2, 3, 5, 3, 2, 4, 2], pipe_vol=.45, bright=850, vol=.55)


if __name__ == "__main__":
    a = sys.argv[1:]
    if not a or "fx" in a: fx()
    if not a or "music" in a: music()
    elif a[0] == "one":
        real = tune
        tune = lambda name, *b, **k: real(name, *b, **k) if name == a[1] else None
        music()
    print(len(os.listdir(OUT)), "files")
