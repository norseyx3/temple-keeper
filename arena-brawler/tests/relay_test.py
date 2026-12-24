#!/usr/bin/env python3
"""The relay's rules, without a network: python3 tests/relay_test.py"""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "relay"))
from server import Relay, QUIET
class Wire:
    def __init__(s): s.out = []
    def sendto(s, d, a): s.out.append((d, a))
    def take(s): o, s.out = s.out, []; return o
now = [100.0]; w = Wire(); r = Relay(w, 3, lambda: now[0], tries=4, rooms_each=2)
A, B, C, D = ("1.1.1.1", 1), ("2.2.2.2", 2), ("3.3.3.3", 3), ("4.4.4.4", 4)
def ask(kind, addr, tok, tail, game=b"g", cookie=None):
    body = lambda c: (kind + tok * 16 + c + game.ljust(12, b"\0") + tail).ljust(64, b"\0")
    r.hear(body(cookie or b"\0" * 8), addr); o = w.take()
    if cookie or not o or o[0][0][:1] != b"C": return o
    assert len(o[0][0]) <= 64; r.hear(body(o[0][0][1:]), addr); return w.take()
code = ask(b"H", A, b"a", b"\x02")[0][0]; assert code[:1] == b"R" and len(code) == 6; code = code[1:]
assert ask(b"H", A, b"a", b"\x02")[0][0][1:] == code, "asking twice gives the same room"
assert ask(b"J", B, b"b", code) == [(b"K", B)]
assert ask(b"J", B, b"b", code, cookie=b"12345678")[0][0][:1] == b"C", "a made-up cookie is no use"
assert ask(b"J", C, b"c", code, b"other")[0][0] == b"N\x01", "another game's room"
assert ask(b"J", C, b"c", code.lower()) == [(b"K", C)]
assert ask(b"J", D, b"d", code)[0][0] == b"N\x02", "full"
r.hear(b"Dhello", B); assert w.take() == [(b"D\x01hello", A)]
r.hear(b"D\x02hi", A); assert w.take() == [(b"Dhi", C)], "only to the one it is for"
r.hear(b"Dspam", D); r.hear(b"D\x09x", A); assert w.take() == [], "strangers and empty seats"
r.hear(b"D" + b"x" * 1500, B); assert w.take() == [], "too long"
B2 = ("2.2.2.2", 99); r.hear(b"P" + b"b" * 16, B2); w.take(); r.hear(b"Dstill me", B2); assert w.take() == [(b"D\x01still me", A)], "another port, same person"
n = sum(1 for _ in range(400) if (r.hear(b"D" + b"x" * 1000, B2), w.take())[1]); assert 60 < n < 90, n
r.hear(b"X" + b"c" * 16, C); assert w.take() == [(b"G\x02", A)]
for k in range(4): assert ask(b"J", D, b"d", b"ZZZZZ")[0][0] == b"N\x01"
assert ask(b"J", D, b"d", b"ZZZZZ")[0][0] == b"N\x04", "guessing"
assert ask(b"H", ("1.1.1.1", 7), b"e", b"\x02")[0][0][:1] == b"R" and ask(b"H", ("1.1.1.1", 8), b"f", b"\x02")[0][0] == b"N\x03"
now[0] += QUIET - 1; r.hear(b"P" + b"b" * 16, B2); w.take(); now[0] += 2; r.sweep(); assert (b"Z", B2) in w.take() and not r.rooms and not r.people and not r.tokens, "a silent host takes the room along"
print("relay ok")
