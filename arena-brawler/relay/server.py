#!/usr/bin/env python3
"""A small relay for games where one player hosts. Nothing to install: Python 3.9 or newer, one UDP port.

    python3 server.py [--port 24650] [--rooms 500]

The host asks for a room and gets a code of five letters. Friends send the code. From then on the relay hands packets
between the host and each guest, so nobody has to open a port and no player ever sees another player's address.
What is inside the packets is the game's own business: the relay does not read, change or keep it, and it writes no
addresses to its log. The game's side of this is relay.gd.

To the relay                                      From the relay
  H token cookie game seats   a room, please        C cookie       say that again with this, so I know your address is real
  J token cookie game code    let me in             R code         your room
  D [guest] data              pass this on          K              you are in
  P token                     still here            N why          no: 1 no such room, 2 full, 3 too many rooms, 4 too many tries
  X token                     goodbye               D [guest] data somebody sent this
                                                    P              still here, G guest: they left, Z: the room is closed
Only the host's D carries the number of a guest."""
import argparse, collections, hashlib, hmac, os, secrets, socket, time

LETTERS = "BCDFGHJKLMNPQRSTVWXZ"         # no vowels, so no words, and nothing that looks like a digit
ASK = 64                                # an H or J is at least this long, and no answer to a stranger is longer than what they sent
QUIET = 20.0                            # seconds without a word before someone counts as gone
RATE = {"host": 600_000, "guest": 80_000}   # bytes a second
MOST = 1400


class Person:
    __slots__ = ("addr", "token", "seen", "room", "gid", "left", "at", "rate")

    def __init__(self, addr, token, room, gid, now):
        self.addr, self.token, self.room, self.gid, self.seen = addr, token, room, gid, now
        self.rate = RATE["host" if gid == 0 else "guest"]; self.left, self.at = float(self.rate), now

    def may(self, n, now):              # a bucket that fills at `rate`
        self.left = min(self.rate, self.left + (now - self.at) * self.rate) - n; self.at = now
        if self.left < 0: self.left += n; return False
        return True


class Room:
    __slots__ = ("code", "game", "host", "guests", "seats")

    def __init__(self, code, game, seats): self.code, self.game, self.seats, self.host, self.guests = code, game, seats, None, {}


class Relay:
    def __init__(self, sock, most_rooms=500, clock=time.monotonic, tries=12, rooms_each=8):
        self.sock, self.most, self.clock, self.tries, self.rooms_each = sock, most_rooms, clock, tries, rooms_each
        self.rooms, self.people, self.tokens = {}, {}, {}      # by code, by address, by token
        self.key = secrets.token_bytes(32); self.missed = collections.Counter(); self.swept = self.forgot = clock(); self.passed = 0

    def send(self, data, addr):
        try: self.sock.sendto(data, addr)
        except OSError: pass

    def cookie(self, addr, back=0):
        t = int(self.clock() // 30) - back
        return hmac.new(self.key, f"{addr[0]}|{addr[1]}|{t}".encode(), hashlib.sha256).digest()[:8]

    def real(self, data, addr):         # have they shown that packets to this address reach them?
        got = data[17:25]
        if any(hmac.compare_digest(got, self.cookie(addr, b)) for b in (0, 1)): return True
        self.send(b"C" + self.cookie(addr), addr); return False

    def hear(self, data, addr):
        now = self.clock(); what = data[:1]; p = self.people.get(addr)
        if what == b"D":
            if p is None or len(data) > MOST or not p.may(len(data), now): return
            p.seen = now; self.passed += len(data)
            if p.gid == 0:
                g = p.room.guests.get(data[1]) if len(data) > 2 else None
                if g: self.send(b"D" + data[2:], g.addr)
            elif p.room.host: self.send(b"D" + bytes((p.gid,)) + data[1:], p.room.host.addr)
        elif what == b"P" and len(data) >= 17:
            q = self.tokens.get(data[1:17])
            if q is None: self.send(b"Z", addr); return
            if q.addr != addr:          # their router gave them another port: the token says it is still them
                if addr in self.people: return
                self.people.pop(q.addr, None); q.addr = addr; self.people[addr] = q
            q.seen = now; self.send(b"P", addr)
        elif what == b"X" and len(data) >= 17:
            q = self.tokens.get(data[1:17])
            if q: self.gone(q)
        elif what in (b"H", b"J") and len(data) >= ASK:
            if not self.real(data, addr): return
            token, game = data[1:17], data[25:37]
            if p and p.token != token: self.gone(p); p = None
            if token in self.tokens: p = self.tokens[token]
            if what == b"H": self.host(p, token, game, data[37], addr, now)
            else: self.join(p, token, game, data[37:42].decode("ascii", "replace").upper(), addr, now)

    def host(self, p, token, game, seats, addr, now):
        if p is None:
            mine = sum(1 for r in self.rooms.values() if r.host.addr[0] == addr[0])
            if len(self.rooms) >= self.most or mine >= self.rooms_each: self.send(b"N\x03", addr); return
            code = next(c for c in iter(lambda: "".join(secrets.choice(LETTERS) for _ in range(5)), None) if c not in self.rooms)
            r = Room(code, game, max(1, min(seats, 32))); p = r.host = Person(addr, token, r, 0, now)
            self.rooms[code] = r; self.people[addr] = p; self.tokens[token] = p
        if p.gid == 0: self.send(b"R" + p.room.code.encode(), addr)

    def join(self, p, token, game, code, addr, now):
        if p is None:
            if self.missed[addr[0]] >= self.tries: self.send(b"N\x04", addr); return
            r = self.rooms.get(code)
            if r is None or r.game != game: self.missed[addr[0]] += 1; self.send(b"N\x01", addr); return
            if len(r.guests) >= r.seats: self.send(b"N\x02", addr); return
            gid = next(i for i in range(1, 256) if i not in r.guests)
            p = r.guests[gid] = Person(addr, token, r, gid, now); self.people[addr] = p; self.tokens[token] = p
        if p.gid: self.send(b"K", addr)

    def gone(self, p):
        self.people.pop(p.addr, None); self.tokens.pop(p.token, None); r = p.room
        if p.gid == 0:
            self.rooms.pop(r.code, None)
            for g in list(r.guests.values()): self.people.pop(g.addr, None); self.tokens.pop(g.token, None); self.send(b"Z", g.addr)
            r.guests.clear()
        elif r.guests.pop(p.gid, None): self.send(b"G" + bytes((p.gid,)), r.host.addr)

    def sweep(self):                    # now and then: who has gone quiet?
        now = self.clock()
        if now - self.swept < 2.0: return
        self.swept = now
        for p in [p for p in self.tokens.values() if now - p.seen > QUIET]:
            if p.token in self.tokens: self.gone(p)
        if now - self.forgot > 60.0: self.forgot = now; self.missed.clear()


def main():
    a = argparse.ArgumentParser(); a.add_argument("--port", type=int, default=int(os.environ.get("PORT", 24650))); a.add_argument("--rooms", type=int, default=500)
    a.add_argument("--bind", default="0.0.0.0"); a = a.parse_args()
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); s.setsockopt(socket.SOL_SOCKET, socket.SO_RCVBUF, 1 << 21); s.bind((a.bind, a.port)); s.settimeout(1.0)
    r = Relay(s, a.rooms); said = time.monotonic(); print(f"relay on UDP {a.port}", flush=True)
    while True:
        try: data, addr = s.recvfrom(2048); r.hear(data, addr)
        except socket.timeout: pass
        except ConnectionError: pass     # somebody closed their game; Windows reports it here
        r.sweep()
        if time.monotonic() - said > 600: said = time.monotonic(); print(f"{len(r.rooms)} rooms, {len(r.people)} people, {r.passed // 1000} kB passed on", flush=True)


if __name__ == "__main__":
    try: main()
    except KeyboardInterrupt: pass
