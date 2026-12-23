"""Writes the stand-in music and sounds: small lyre pieces in old Greek modes.
Drop your own <name>.ogg into audio/ to replace any of them.   python3 tools/music.py [name ...]"""
import pathlib, random, subprocess, sys, tempfile, wave
import numpy as np

OUT = pathlib.Path(__file__).resolve().parent.parent / "audio"
SR = 32000
MODES = dict(dorian=[0, 2, 3, 5, 7, 9, 10], phrygian=[0, 1, 3, 5, 7, 8, 10], lydian=[0, 2, 4, 6, 7, 9, 11], ionian=[0, 2, 4, 5, 7, 9, 11], aeolian=[0, 2, 3, 5, 7, 8, 10])


def pluck(freq, dur, bright=1.0):
    t = np.arange(int(SR * dur), dtype=np.float32) / SR
    out = np.zeros_like(t)
    for k in range(1, 9):
        if freq * k > SR * .45:
            break
        out += np.sin(2 * np.pi * freq * k * (1 + .0002 * k * k) * t) * np.exp(-t * (1.3 + .9 * k)) * abs(np.sin(k * .9)) / k ** (1.5 - .4 * bright)
    return out * np.minimum(1, t * 400)


def pipe(freq, dur):
    t = np.arange(int(SR * dur), dtype=np.float32) / SR
    v = 2 * np.pi * freq * t + .02 * freq / 5 * np.sin(2 * np.pi * 5 * t) * np.minimum(1, t * 2)
    env = np.minimum(1, t * 9) * np.minimum(1, (dur - t) * 7)
    return (np.sin(v) + .28 * np.sin(2 * v) + .12 * np.sin(3 * v)) * env


def tune(seed, mode, root, bpm, bars=16, beats=4, piping=.5, bright=1.0, sway=False):
    r = random.Random(seed)
    sc = MODES[mode]
    note = lambda d: root * 2 ** ((sc[d % 7] + 12 * (d // 7)) / 12)
    beat = 60 / bpm
    n = int(SR * beat * beats * bars)
    mix = np.zeros((n, 2), np.float32)

    def put(at, sig, gain, pan):
        i = (int(at * SR) + np.arange(len(sig))) % n      # tails wrap, so the loop has no seam
        np.add.at(mix[:, 0], i, sig * gain * (1 - pan))
        np.add.at(mix[:, 1], i, sig * gain * pan)

    chords = [r.choice(c) for c in ([[0, 3, 4, 0], [0, 5, 3, 4], [0, 6, 3, 0]], [[3, 4, 5, 4], [5, 3, 6, 4]])]
    motifs = []
    for _ in range(2):
        d, m, at = r.choice([2, 4, 7]), [], 0.0
        while at < beats * 2 - .01:
            ln = r.choice([.5, .5, 1, 1, 1.5] if at < beats * 2 - 2 else [1, 2])
            ln = min(ln, beats * 2 - at)
            m.append((at, d, ln))
            d = max(0, min(10, d + r.choice([-2, -1, -1, 1, 1, 2, 3 if d < 5 else -3])))
            at += ln
        motifs.append(m)
    for bar in range(bars):
        part = 1 if (bar // 4) % 4 == 2 else 0
        ch = chords[part][bar % 4]
        arp = [0, 2, 4, 2] if not sway else [0, 4, 2]
        put(bar * beats * beat, pluck(note(ch) / 2, 3.2, .4), .5, .5)
        for q in range(beats * (1 if sway else 2)):
            at = (bar * beats + q / (1 if sway else 2)) * beat + r.uniform(0, .012)
            put(at, pluck(note(ch + arp[q % len(arp)]), 2, bright * .7), .2 + .05 * (q % 2 == 0), .32)
        if bar % 2 == 0:
            for at, d, ln in motifs[part]:
                if bar % 8 == 6 and at > beats:
                    d = ch
                f = note(d + 7)
                when = (bar * beats + at) * beat + r.uniform(0, .015)
                put(when, pluck(f, 2.4, bright), .33, .62)
                if (bar // 4) % 2 and r.random() < .5 + piping:
                    put(when, pipe(f, max(.25, ln * beat * .95)), .085 * piping * 2, .7)
    for d, g in ((.031, .18), (.067, .13), (.113, .09), (.171, .06)):      # a small stone room
        mix += np.roll(mix[:, ::-1], int(d * SR), 0) * g
    return mix


def save(name, x, peak=.7):
    x = np.asarray(x, np.float32)
    x = x if x.ndim == 2 else np.stack([x, x], 1)
    x = x / max(1e-6, np.abs(x).max()) * peak
    with tempfile.NamedTemporaryFile(suffix=".wav") as f:
        with wave.open(f.name, "wb") as w:
            w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", f.name, "-c:a", "libvorbis", "-q:a", "3", str(OUT / f"{name}.ogg")], check=True)


def seq(notes, gap, dur=1.4, bright=1):
    x = np.zeros(int(SR * (gap * len(notes) + dur)), np.float32)
    for i, f in enumerate(notes):
        s = pluck(f, dur, bright)
        a = int(i * gap * SR)
        x[a:a + len(s)] += s[:len(x) - a]
    return x


def noise(dur, fall, smooth):
    x = np.random.default_rng(1).normal(size=int(SR * dur)).astype(np.float32)
    x = np.convolve(x, np.ones(smooth) / smooth, "same")
    return x * np.exp(-np.arange(len(x)) / SR * fall)


TUNES = dict(
    title=lambda: tune(7, "lydian", 146.8, 76, piping=.8),
    temple=lambda: tune(21, "dorian", 146.8, 84),
    gate=lambda: tune(4, "ionian", 130.8, 92, piping=.7),
    market=lambda: tune(12, "ionian", 164.8, 118, bright=1.3, piping=.6),
    grove=lambda: tune(31, "lydian", 130.8, 80, piping=1),
    shrine=lambda: tune(9, "phrygian", 123.5, 58, bars=12, piping=.6, bright=.6),
    forge=lambda: tune(15, "dorian", 110, 104, bright=1.4, piping=.1),
    gallery=lambda: tune(18, "aeolian", 138.6, 62, bars=12, piping=.4, bright=.6),
    labyrinth=lambda: tune(27, "phrygian", 110, 66, bars=12, piping=.8, bright=.7),
    cove=lambda: tune(33, "dorian", 130.8, 88, beats=3, sway=True, piping=1),
    dorm=lambda: tune(40, "ionian", 116.5, 60, bars=12, beats=3, sway=True, bright=.5, piping=.2),
    rooftop=lambda: tune(44, "lydian", 138.6, 54, bars=12, bright=.8, piping=.7),
    throne=lambda: tune(50, "aeolian", 98, 68, bars=12, bright=1.1, piping=.5),
)
SOUNDS = dict(
    click=lambda: seq([587], .1, .3, .6) * .5,
    step=lambda: np.concatenate([noise(.16, 30, 40), noise(.2, 26, 50) * .8]),
    sleep=lambda: seq([440, 392, 330, 294, 220], .28, 2),
    love=lambda: seq([294, 370, 440, 587, 740, 880], .13, 2.6, 1.2),
    friend=lambda: seq([294, 392, 494, 587], .15, 2.2),
    spurned=lambda: seq([330, 311, 233, 220], .3, 2.4, .5),
    meet=lambda: seq([587, 880], .1, 1.4),
)

if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for n in sys.argv[1:] or [*TUNES, *SOUNDS]:
        save(n, TUNES[n]() if n in TUNES else SOUNDS[n](), .7 if n in TUNES else .45)
