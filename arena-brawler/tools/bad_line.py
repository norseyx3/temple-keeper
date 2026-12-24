#!/usr/bin/env python3
"""A poor connection for testing: passes UDP from port 24600 to the host at 24547, late and with losses.
bad_line.py [delay ms each way] [percent lost] [seconds] [other port]"""
import heapq, random, select, socket, sys, time
wait, loss, life = float(sys.argv[1]) / 1000, float(sys.argv[2]) / 100, float(sys.argv[3])
front = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); front.bind(("127.0.0.1", 24600)); TO = int(sys.argv[4]) if len(sys.argv) > 4 else 24547
backs, whose, queue, n, end = {}, {}, [], 0, time.time() + life
while time.time() < end:
    ready, _, _ = select.select([front, *whose], [], [], 0.002)
    for s in ready:
        try: data, src = s.recvfrom(65536)
        except ConnectionError: continue
        if s is front:
            if src not in backs:
                b = socket.socket(socket.AF_INET, socket.SOCK_DGRAM); b.connect(("127.0.0.1", TO)); backs[src] = b; whose[b] = src
            out, to = backs[src], None
        else: out, to = front, whose[s]
        if random.random() < loss: continue
        n += 1; heapq.heappush(queue, (time.time() + wait + random.random() * wait * 0.3, n, out, to, data))
    while queue and queue[0][0] <= time.time():
        _, _, out, to, data = heapq.heappop(queue)
        try: out.sendto(data, to) if to else out.send(data)
        except OSError: pass
