#!/usr/bin/env python3
"""Composes the music of three arenas as art/music/<name>.ogg: Pillars of the Duat, Roots of Yggdrasil, Gardens of Kunlun.
Everything is written below as steps of a scale and lengths in eighths ("3:2" = the fourth note, two eighths; "." = rest; "3+" = an
octave up, "3-" = an octave down). Whatever rings past the end is folded back onto the beginning, so it loops without a seam.
Usage: python3 tools/music.py [name] [folder]"""
import subprocess, sys
import numpy as np
R = 44100; rng = np.random.default_rng(5)
def T(d): return np.arange(int(R * d)) / R
def band(x, lo, hi):
    f = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(np.fft.rfft(x) / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4), len(x))
def noise(n, lo, hi): x = band(rng.standard_normal(n), lo, hi); return x / np.abs(x).max()
def swell(t, d, a, z): return np.clip(t / a, 0, 1) ** 1.5 * np.clip((d - t) / z, 0, 1) ** 1.5
def tone(f, t, parts, vib=0.0, rate=5.2):   # vibrato that comes in once the note has settled
    p = f * t + vib * f / rate * 0.01 * np.sin(2 * np.pi * rate * t) * np.clip((t - 0.25) / 0.5, 0, 1); return sum(a * np.sin(2 * np.pi * k * p + k) for k, a in parts if k * f < 15000)

# ---- instruments: (pitch, seconds) -> one note, about as loud as each other
def pluck(f, d, bright, soft, last):   # a string: the higher the partial, the sooner it dies
    t = T(last); n = np.arange(1, 26); n = n[n * f * 1.02 < 14000]; at = 0.21; x = sum(np.sin(np.pi * k * at) / k ** (1.9 - bright) * np.sin(2 * np.pi * f * k * np.sqrt(1 + 0.00009 * k * k) * t + rng.uniform(0, 0.4)) * np.exp(-t * (soft + 0.42 * k)) for k in n); x *= np.minimum(1, t * 900) * np.minimum(1, (last - t) * 8)
    return x / np.abs(x).max()
def harp(f, d): return pluck(f, d, 0.35, 1.3, 2.6)
def oud(f, d): return pluck(f, d, 0.75, 2.6, 1.5) + 0.12 * np.pad(noise(1800, 300, 2500) * np.exp(-np.arange(1800) / 300), (0, int(R * 1.5) - 1800))
def zither(f, d): return pluck(f, d, 0.8, 1.7, 2.2)
def flute(f, d, breath=0.16, vib=0.7):
    d = max(d, 0.18); t = T(d + 0.12); e = swell(t, d + 0.12, 0.07, 0.16); return e * (tone(f, t + 0.0009 * np.exp(-t * 22), [(1, 1), (2, 0.3), (3, 0.16), (4, 0.05)], vib) + breath * noise(len(t), f * 0.8, f * 3.5)) * 0.8
def ney(f, d): return flute(f, d, 0.34, 0.9)
def dizi(f, d): t = T(max(d, 0.18) + 0.12); x = flute(f, d, 0.12, 0.8); return x + 0.07 * np.tanh(3 * x) * np.sin(2 * np.pi * f * 5 * t)
def fiddle(f, d):   # bowed, with strings beneath that ring along
    d = max(d, 0.2); t = T(d + 0.15); e = swell(t, d + 0.15, 0.09, 0.2); x = tone(f, t, [(k, 1 / k ** 1.15) for k in range(1, 15)], 0.6) + 0.5 * tone(f * 1.003, t, [(k, 1 / k ** 1.3) for k in range(1, 10)], 0.4); return e * band(x, 180, 3000) * 0.55
def horn(f, d): t = T(d + 0.2); e = swell(t, d + 0.2, 0.16, 0.3); return e * sum(np.sin(2 * np.pi * f * k * t) / k ** 1.5 * e ** (0.25 * k) for k in range(1, 9)) * 0.7
def choir(f, d): t = T(d + 0.5); return swell(t, d + 0.5, min(0.7, d / 3), 0.8) * band(sum(tone(f * q, t + q, [(k, 1 / k) for k in range(1, 12)], 0.5, 4.6 + q * 0.4) for q in (0.996, 1.0, 1.005)), 250, 1300) * 0.35
def bell(f, d): t = T(3.0); return sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * (1.1 + 0.8 * k)) for k, a in [(1, 1), (2.76, 0.45), (5.4, 0.2)]) * np.minimum(1, t * 700) * 0.7
def gong(f, d): t = T(6.0); return sum(a * np.sin(2 * np.pi * f * k * t + k) * np.exp(-t * (0.55 + 0.25 * k)) * np.minimum(1, t * (30 / k)) for k, a in [(1, 1), (1.47, 0.6), (2.09, 0.55), (2.56, 0.4), (3.4, 0.3), (4.6, 0.2)]) * 0.5
def skin(f, last, slap, lo=250, hi=2500):   # any drum
    t = T(last); return np.sin(2 * np.pi * np.cumsum(f * (1 + 0.7 * np.exp(-t * 38))) / R) * np.exp(-t * 4.6 / last) * np.minimum(1, t * 600) + slap * noise(len(t), lo, hi) * np.exp(-t * 55)
def dum(f, d): return skin(72, 0.5, 0.18)
def tek(f, d): return 0.55 * skin(330, 0.12, 0.9, 900, 6000)
def big(f, d): return skin(52, 0.9, 0.25)
def mid(f, d): return 0.7 * skin(98, 0.4, 0.3)
def rattle(f, d): t = T(0.16); return noise(len(t), 4500, 11000) * np.minimum(1, t * 90) * np.exp(-t * 26) * 0.5   # a sistrum
def wood(f, d): t = T(0.18); return sum(a * np.sin(2 * np.pi * 820 * k * t) for k, a in [(1, 1), (2.7, 0.3)]) * np.exp(-t * 42) * np.minimum(1, t * 1500) * 0.5

class Score:
    def __init__(s, root, scale, eighth, eighths): s.root = root; s.scale = scale; s.e = eighth; s.n = int(R * eighth * eighths); s.dry = np.zeros((2, s.n)); s.wet = np.zeros((2, s.n))
    def pitch(s, w):
        up = w.count("+") - w.count("-"); k = int(w.strip("+-")); return s.root * 2 ** ((s.scale[k % len(s.scale)] + 12 * (k // len(s.scale) + up)) / 12)
    def put(s, x, at, vol, pan, room):
        i = (int(at * s.e * R) + np.arange(len(x))) % s.n   # folded round the end
        for side, g in ((0, np.cos((pan + 1) * np.pi / 4)), (1, np.sin((pan + 1) * np.pi / 4))): np.add.at(s.dry[side], i, x * vol * g); np.add.at(s.wet[side], i, x * vol * g * room)
    def play(s, inst, text, at, vol, pan=0.0, room=0.35, octave=0, human=0.012):
        for w in text.replace("|", " ").split():
            name, _, long = w.partition(":"); long = float(long or 1)
            if name != ".":
                f = [s.pitch(q) * 2 ** octave for q in name.split(",")] if name != "x" else [0.0]
                for j, q in enumerate(f): s.put(inst(q, long * s.e), at + rng.normal(0, human) / s.e * 0.5 + 0.02 / s.e * j, vol * rng.uniform(0.86, 1.05), pan, room)
            at += long
        return at
    def save(s, name, folder, loud=-16.0):
        t = T(2.4); mix = []
        for side in range(2): tail = noise(len(t), 150, 5200) * np.exp(-t * 2.9) * np.minimum(1, t * 60); tail /= np.sqrt((tail ** 2).sum()); full = np.zeros(s.n); full[:len(tail)] = tail; mix.append(s.dry[side] + 0.8 * np.fft.irfft(np.fft.rfft(s.wet[side]) * np.fft.rfft(full), s.n))
        x = np.array(mix); x = np.array([band(q, 32, 13000) for q in x]); x /= np.sqrt((x ** 2).mean()); x = np.tanh(x * 0.17 / 0.95) * 0.95
        raw = (x.T * 32767).astype("<i2").tobytes()
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(R), "-ac", "2", "-i", "-", "-af", f"volume={LEVEL.get(name, 0)}dB", "-c:a", "libvorbis", "-q:a", "3.5", "-fflags", "+bitexact", "-flags:a", "+bitexact", "-map_metadata", "-1", f"{folder}/{name}.ogg"], input=raw, check=True)
LEVEL = {"duat": -3.2, "yggdrasil": -3.1, "kunlun": -3.6}   # as loud as the older tracks

def duat():   # by boat, at night, through twelve gates. D E-flat F-sharp G A B-flat C
    s = Score(146.83, [0, 1, 4, 5, 7, 8, 10], 60 / 96 / 2, 24 * 8)
    for bar in range(24):
        at = bar * 8; full = bar >= 8
        s.play(dum, "x:3 .:1 x:2 .:2", at, 0.62, 0, 0.12); s.play(tek, ".:1 x:2 x:3 x:1 x:1" if bar % 4 != 3 else ".:1 x:2 x:1 x:1 x:1 x:.5 x:.5 x:1", at, 0.26 if full else 0.16, 0.25, 0.3)
        if full: s.play(rattle, ".:2 x:2 .:2 x:1 x:1", at, 0.16, -0.45, 0.35)
        low = ["0-", "0-", "5--", "0-", "0-", "3-", "1-", "0-"][bar % 8]; fig = {"0-": "0 4 0+ 4 1+ 0+ 4 2", "5--": "5- 2 5 2 0+ 5 2 0", "3-": "3- 0 3 5 0+ 5 3 0", "1-": "1 3 5 3 1+ 5 3 1"}[low]
        s.play(harp, fig, at, 0.24, -0.3, 0.45); s.play(horn, low + ":8", at, 0.16, 0.1, 0.4, -1)
        if bar >= 16: s.play(choir, {"0-": "0,4:8", "5--": "2,5:8", "3-": "3,0+:8", "1-": "1,5:8"}[low], at, 0.13, 0.0, 0.7)
    tune = "4:3 5:1 4:2 3:1 2:1 | 1:2 2:1 1:1 0:4 | 5:3 6:1 5:2 4:1 5:1 | 4:6 .:2 | 0+:3 6:1 5:2 4:1 5:1 | 3:2 4:1 5:1 4:2 3:2 | 2:1 3:1 2:1 1:1 3:2 1:2 | 0:6 .:2"
    s.play(ney, tune, 8 * 8, 0.23, 0.15, 0.6, 1)
    s.play(oud, "0:1 0:1 .:2 1:1 0:1 .:2 | .:4 2:1 1:1 0:2 | .:8 | 2:1 3:1 4:2 .:4 | .:8 | .:8 | .:8 | 0:1 1:1 2:1 3:1 4:1 3:1 2:1 1:1", 0, 0.26, 0.4, 0.4)
    s.play(oud, "4:1 4:.5 5:.5 4:1 3:1 2:1 3:1 4:2 | 1:1 2:1 3:1 2:1 1:1 0:3 | 5:1 5:.5 6:.5 5:1 4:1 3:1 4:1 5:2 | 4:1 3:1 2:1 3:1 4:4 | 0+:1 0+:.5 1+:.5 0+:1 6:1 5:1 6:1 0+:2 | 5:1 4:1 3:1 5:1 4:1 3:1 2:2 | 1:1 2:1 3:1 5:1 3:1 2:1 1:2 | 0:4 .:4", 16 * 8, 0.34, 0.3, 0.45)
    s.play(ney, ".:8 | .:4 4:4 | .:8 | .:4 4+:4 | .:8 | .:4 5:2 4:2 | 3:8 | 4:6 .:2", 16 * 8, 0.17, -0.35, 0.8, 1); return s

def yggdrasil():   # three roots, so everything goes in threes. D minor with a bright sixth
    s = Score(146.83, [0, 2, 3, 5, 7, 9, 10], 60 / 100 / 3 * 1.0, 24 * 12)
    chords = ["0-", "0-", "6--", "3-", "0-", "2-", "6--", "0-"]; upper = {"0-": "0 4 0+ 2+ 0+ 4", "6--": "6- 3 6 1+ 6 3", "3-": "3 5 0+ 3+ 0+ 5", "2-": "2 4 6 2+ 6 4"}
    for bar in range(24):
        at = bar * 12; c = chords[bar % 8]; full = bar >= 8
        s.play(big, "x:6 x:4 x:2" if bar % 2 else "x:6 x:6", at, 0.62, 0, 0.2); s.play(mid, ".:4 x:2 .:3 x:1 x:2" if full else ".:9 x:3", at, 0.30, 0.3, 0.25)
        s.play(harp, upper[c] + " " + upper[c], at, 0.21, -0.35, 0.5); s.play(fiddle, c + ":12", at, 0.17, -0.1, 0.35); s.play(fiddle, {"0-": "4-:12", "6--": "3-:12", "3-": "0:12", "2-": "6-:12"}[c], at, 0.10, 0.2, 0.35)
        if bar % 4 == 0 or bar >= 16: s.play(bell, {"0-": "0+:12", "6--": "1+:12", "3-": "3+:12", "2-": "2+:12"}[c], at, 0.10, 0.5, 0.8, 1)
        if bar >= 16: s.play(choir, {"0-": "0,2,4:12", "6--": "1,3,6-:12", "3-": "0,3,5:12", "2-": "2,4,6-:12"}[c], at, 0.11, 0, 0.7)
    s.play(horn, "0:6 4:6 | 4:9 .:3 | 3:6 1:6 | 3:3 5:3 3:6 | 0:6 4:6 | 6:6 4:6 | 3:6 1:3 6-:3 | 0:10 .:2", 0, 0.24, 0.15, 0.6)
    tune = "0:3 2:1 3:2 4:4 .:2 | 4:2 5:1 4:3 2:2 3:1 2:3 | 1:3 3:1 6:2 3:4 1:2 | 0+:4 6:2 5:4 3:2 | 4:3 2:1 3:2 4:4 4:2 | 6:4 4:2 2:4 4:2 | 3:2 2:1 1:3 6-:2 1:1 2:3 | 0:10 .:2"
    s.play(fiddle, tune, 8 * 12, 0.26, 0.1, 0.5, 1)
    s.play(flute, "0+:3 2+:1 0+:2 4:6 | 5:2 4:1 2:3 4:6 | 6:3 1+:1 6:2 3:6 | 5:2 0+:1 5:3 3:6 | 4:3 0+:1 2+:2 4+:6 | 2+:3 1+:1 0+:2 6:6 | 3:2 6:1 1+:3 6:2 3:1 1:3 | 0:4 4:2 0+:4 .:2", 16 * 12, 0.24, -0.2, 0.7, 1)
    s.play(fiddle, "0:12 | 4:12 | 3:12 | 0+:6 5:6 | 4:12 | 6:6 4:6 | 3:6 1:6 | 0:10 .:2", 16 * 12, 0.16, 0.3, 0.5); return s

def kunlun():   # peaches take three thousand years, so there is no hurry. Five notes: D E F-sharp A B
    s = Score(146.83, [0, 2, 4, 7, 9], 60 / 84 / 2, 20 * 8)
    chords = ["0-", "4--", "3--", "0-"]; roll = {"0-": "0 2 3 0+ 2+ 0+ 3 2", "4--": "4- 1 2 4 1+ 4 2 1", "3--": "3- 0 1 3 1+ 3 1 0"}
    for bar in range(20):
        at = bar * 8; c = chords[bar % 4]
        s.play(zither, roll[c], at, 0.27, -0.35, 0.45); s.play(horn, c + ":8", at, 0.13, 0.0, 0.4, -1)
        s.play(wood, ".:2 x:2 .:2 x:1 x:1" if bar >= 4 else ".:6 x:2", at, 0.16, 0.45, 0.4); s.play(mid, "x:5 x:3" if bar >= 4 else "x:8", at, 0.42, 0, 0.25)
        if bar % 4 == 0: s.play(gong, "0-:8", at, 0.20, 0.2, 0.5, -1)
        if bar >= 12: s.play(choir, {"0-": "0,3:8", "4--": "1,4:8", "3--": "1,3:8"}[c], at, 0.12, 0, 0.7)
    s.play(dizi, "3:3 4:1 0+:2 4:1 3:1 | 2:2 3:1 2:1 1:4 | 1:1 2:1 3:2 4:2 3:1 1:1 | 0:6 .:2 | 0+:3 1+:1 2+:2 1+:1 0+:1 | 4:2 0+:1 4:1 2:4 | 3:1 4:1 3:1 2:1 1:2 3:2 | 0:6 .:2", 4 * 8, 0.20, 0.15, 0.6, 1)
    s.play(zither, "0+:.5 0+:.5 4:1 3:2 2:1 3:1 0+:2 | 4:.5 4:.5 2:1 1:2 2:1 4:3 | 3:.5 3:.5 4:1 0+:1 1+:1 0+:1 4:1 3:2 | 2:1 1:1 0:2 .:4 | 2+:.5 2+:.5 1+:1 0+:2 4:1 0+:1 2+:2 | 1+:.5 1+:.5 4:1 2:2 4:1 1+:3 | 0+:1 4:1 3:1 1:1 3:1 4:1 3:2 | 0:4 .:4", 12 * 8, 0.33, 0.3, 0.45, 1)
    s.play(dizi, ".:8 | .:4 1+:4 | .:8 | 3:4 0+:4 | .:8 | .:4 4:4 | .:8 | 0:6 .:2", 12 * 8, 0.16, -0.35, 0.8, 1)
    s.play(zither, ".:8 | .:4 1:1 2:1 4:2 | .:8 | 0:1 1:1 2:1 3:1 4:1 0+:1 1+:1 2+:1", 0, 0.24, 0.3, 0.5, 1); return s

if __name__ == "__main__":
    want = sys.argv[1] if len(sys.argv) > 1 else ""; folder = sys.argv[2] if len(sys.argv) > 2 else "art/music"
    for f in (duat, yggdrasil, kunlun):
        if f.__name__.startswith(want): f().save(f.__name__, folder); print(f.__name__)
