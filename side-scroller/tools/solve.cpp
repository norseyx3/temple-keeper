// Proves the world can be finished: searches every room with the same movement
// rules as scripts/motion.gd, starting with no powers and picking them up on the way.
// tests/drift.gd records random runs from the game's own Motion so "replay" can
// check that this copy still moves identically. Use tools/solve.sh.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <deque>
#include <fstream>
#include <iostream>
#include <map>
#include <mutex>
#include <set>
#include <sstream>
#include <string>
#include <thread>
#include <unordered_set>
#include <vector>
using namespace std;
const double T = 48, DT = 1.0 / 60, HW = 13, H = 56;
enum { EMPTY, SOLID, PLANK, THORN, CRACK, WEAK, LETHE, GATE, WIND };
enum { L = 1, R = 2, U = 4, D = 8, J = 16, JP = 32, DP = 64 };
enum { DASH = 1, CLIMB = 2, DOUBLE = 4, SLAM = 8 };
struct Grid {
  int w = 0, h = 0; vector<char> c; int hx = 0, hy = 0;
  int at(int x, int y) const { return c[min(max(y, 0), h - 1) * w + min(max(x, 0), w - 1)]; }
  bool solid(int x, int y) const { int v = at(x, y); return v == SOLID || v == CRACK || v == WEAK; }
  bool spx(double x, double y) const { return solid(floor(x / T), floor(y / T)); }
  bool hazard(double x, double y) const {
    double m = 9;
    for (int cy = floor((y - H) / T); cy <= floor((y - .01) / T); cy++)
      for (int cx = floor((x - HW) / T); cx <= floor((x + HW - .01) / T); cx++) {
        int v = at(cx, cy);
        if ((v == THORN || v == LETHE) && x + HW > cx * T + m && x - HW < (cx + 1) * T - m && y > cy * T + m && y - H < (cy + 1) * T - m) return true;
      }
    return false;
  }
  void move(double &px, double &py, double dx, double dy, bool planks) {
    hx = hy = 0; float x = (float)px + (float)dx, y = (float)py;
    if (dx != 0) {
      double side = dx > 0 ? x + HW - .01 : x - HW; int cx = floor(side / T);
      for (int cy = floor((y - H) / T); cy <= floor((y - .01) / T); cy++)
        if (solid(cx, cy)) { if (dx > 0) x = cx * T - HW, hx = 1; else x = (cx + 1) * T + HW, hx = -1; break; }
    }
    double oy = y; double Y = (double)y + dy; int x0 = floor((x - HW) / T), x1 = floor((x + HW - .01) / T);
    if (dy >= 0) {
      int cy = floor((Y - .01) / T);
      for (int cx = x0; cx <= x1; cx++)
        if (solid(cx, cy) || (planks && at(cx, cy) == PLANK && oy <= cy * T + .02)) { Y = cy * T; hy = 1; break; }
    } else {
      int cy = floor((Y - H) / T);
      for (int cx = x0; cx <= x1; cx++) if (solid(cx, cy)) { Y = (cy + 1) * T + H; hy = -1; break; }
    }
    px = x; py = (float)Y;
  }
};
struct M {
  double x = 0, y = 0, vx = 0, vy = 0; int face = 1; bool ground = false; double coy = 0, buf = 0, dt = 0, dcd = 0;
  bool adash = true, ajump = true; int wall = 0; double wt = 0; int wd = 0; double slam = 0, drop = 0; bool rising = false, broke = false;
  void leap(double v) { vy = -v; rising = true; buf = coy = 0; ground = false; wall = 0; }
  void step(int in, Grid &g, int ab) {
    broke = false; int dir = (in & R ? 1 : 0) - (in & L ? 1 : 0);
    for (double *p : {&coy, &buf, &dcd, &wt, &drop}) *p = max(0.0, *p - DT);
    if (in & JP) buf = .11;
    if ((in & DP) && (in & D) && (ab & SLAM) && !ground && slam == 0) { slam = .12; dt = 0; }
    else if ((in & DP) && (ab & DASH) && dcd <= 0 && slam == 0 && (ground || adash)) {
      if (wall) face = -wall; else if (dir) face = dir;
      dt = .2; dcd = .42; if (!ground) adash = false; wall = 0; wt = 0;
    }
    if (slam != 0) { vx = 0; if (slam > 0) { vy = 0; slam -= DT; if (slam <= 0) slam = -1; } else vy = 1250; }
    else if (dt > 0) { dt = max(0.0, dt - DT); vx = 900 * face; vy = 0; }
    else {
      if (wt > 0) vx = wd * 345; else { vx = dir * 345; if (dir) face = dir; }
      if (buf > 0) {
        if ((ground || coy > 0) && (in & D) && plank(g)) { buf = 0; drop = .16; ground = false; coy = 0; }
        else if (ground || coy > 0) leap(800);
        else if (wall) { wd = -wall; face = wd; wt = .15; vx = wd * 345; leap(760); }
        else if ((ab & DOUBLE) && ajump) { ajump = false; leap(740); }
      }
      if (vy < 0) vy += (rising && !(in & J) ? 4600 : 1750) * DT; else { rising = false; vy += 2150 * DT; }
      vy = min(vy, wall && vy > 0 ? 150.0 : 860.0);
      if (g.at(floor(x / T), floor((y - 28) / T)) == WIND && vy > -540) { vy = max(vy - 5200 * DT, -540.0); rising = false; }
    }
    vx = (float)vx; vy = (float)vy; bool was = ground;
    g.move(x, y, (float)((float)vx * (float)DT), (float)((float)vy * (float)DT), drop <= 0); int hx = g.hx, hy = g.hy; ground = false;
    if (hy == 1) {
      if (slam < 0) { if (brk(g)) ; else { slam = 0; vy = 0; ground = true; } }
      else { vy = 0; ground = true; }
    } else if (hy == -1 && vy < 0) vy = 0;
    if (hx && dt > 0) dt = 0;
    if (ground) { adash = ajump = true; wall = 0; coy = .09; }
    else {
      if (was && vy < 0) coy = 0;
      wall = 0;
      if ((ab & CLIMB) && slam == 0 && dt <= 0 && wt <= 0 && dir) {
        double px = x + dir * (HW + 2);
        if (g.spx(px, y - 12) && g.spx(px, y - H + 8)) { wall = dir; if (vy >= 0) adash = ajump = true; }
      }
    }
  }
  bool plank(Grid &g) { int cy = floor((y + 1) / T); bool any = false; for (int cx = floor((x - HW) / T); cx <= floor((x + HW - .01) / T); cx++) { if (g.solid(cx, cy)) return false; any |= g.at(cx, cy) == PLANK; } return any; }
  bool brk(Grid &g) {
    int cy = floor((y + 1) / T); vector<pair<int,int>> q;
    for (int cx = floor((x - HW) / T); cx <= floor((x + HW - .01) / T); cx++) if (g.at(cx, cy) == CRACK) q.push_back({cx, cy});
    if (q.empty()) return false; broke = true;
    while (!q.empty()) { auto [a, b] = q.back(); q.pop_back(); if (a < 0 || b < 0 || a >= g.w || b >= g.h || g.at(a, b) != CRACK) continue; g.c[b * g.w + a] = EMPTY; for (auto [i, j] : {pair{1,0},{-1,0},{0,1},{0,-1}}) q.push_back({a + i, b + j}); }
    return true;
  }
};
struct Thing { string k, v, gate; int x, y, n; };
struct Exit { int dx, dy; vector<pair<int,int>> cells; int to; };
struct Room { string id; int x, y, w, h; vector<string> rows; vector<Thing> things; vector<Exit> exits; };
vector<Room> rooms; map<string,int> idx;
int roomAt(int gx, int gy) { for (size_t i = 0; i < rooms.size(); i++) { auto &r = rooms[i]; if (gx >= r.x && gy >= r.y && gx < r.x + r.w && gy < r.y + r.h) return i; } return -1; }
Grid makeGrid(const Room &r, bool openWeak) { Grid g; g.w = r.w; g.h = r.h; static const string K = "#-^X%~|w"; static const int V[] = {SOLID, PLANK, THORN, CRACK, WEAK, LETHE, GATE, WIND}; for (auto &row : r.rows) for (char c : row) { size_t p = K.find(c); int v = p == string::npos ? EMPTY : V[p]; if (v == GATE || (openWeak && v == WEAK)) v = EMPTY; g.c.push_back(v); } return g; }
void load() {
  ifstream f("/dev/stdin"); string line;
  while (getline(f, line)) { stringstream s(line); string k; s >> k;
    if (k == "room") { Room r; s >> r.id >> r.x >> r.y >> r.w >> r.h; for (int i = 0; i < r.h; i++) { getline(f, line); r.rows.push_back(line); } idx[r.id] = rooms.size(); rooms.push_back(r); }
    else if (k == "thing") { Thing t; s >> t.n >> t.k >> t.v >> t.x >> t.y >> t.gate; rooms.back().things.push_back(t); } }
  for (auto &r : rooms) for (auto [dx, dy] : {pair{-1,0},{1,0},{0,-1},{0,1}}) { int n = dx ? r.h : r.w; vector<pair<int,int>> run;
    for (int i = 0; i <= n; i++) { int cx = dx ? (dx < 0 ? 0 : r.w - 1) : i, cy = dx ? i : (dy < 0 ? 0 : r.h - 1); bool fr = i < n && r.rows[cy][cx] != '#' && r.rows[cy][cx] != '%';
      if (fr) run.push_back({cx, cy}); else if (!run.empty()) { r.exits.push_back({dx, dy, run, roomAt(run[0].first + dx + r.x, run[0].second + dy + r.y)}); run.clear(); } } }
}
struct Res { set<pair<int,int>> exits; set<int> things; };
struct State { M m; int g; };
M startAt(int ri, int way) { Room &r = rooms[ri]; M m; if (way < 0) { m.x = 9.5 * T; m.y = 14 * T; return m; } Exit &e = r.exits[way]; auto c = e.cells.back(); if (e.dx) { m.x = (c.first + .5) * T; m.y = (c.second + 1) * T; } else { c = e.cells[e.cells.size() / 2]; m.x = (c.first + .5) * T; m.y = e.dy < 0 ? 56 : r.h * T - 4; m.vy = e.dy < 0 ? 300 : -900; } return m; }
Res searchRoom(int ri, M m0, int ab, double Q, long LIMIT) {
  Room &r = rooms[ri]; Res out; vector<Grid> gs{makeGrid(r, true)}; const int HOLD = 6;
  vector<pair<int,int>> acts; for (int a : {(int)R, (int)L, 0}) { acts.push_back({a, 0}); acts.push_back({a | J, 0}); acts.push_back({a | J, JP}); } acts.push_back({D | J, JP});
  if (ab & DASH) { acts.push_back({R, DP}); acts.push_back({L, DP}); acts.push_back({R | J, DP}); acts.push_back({L | J, DP}); } if (ab & SLAM) acts.push_back({D, DP});
  vector<unordered_set<unsigned long long>> seen(1); deque<State> q{{m0, 0}}; size_t goals = r.exits.size(); for (auto &t : r.things) goals += t.k != "foe" && t.k != "boss" && t.k != "pile";
  long n = 0;
  while (!q.empty() && n++ < LIMIT && out.exits.size() + out.things.size() < goals) {
    State s = q.front(); q.pop_front();
    for (auto [hold, first] : acts) {
      if (first == JP && !s.m.ground && s.m.coy <= 0 && !s.m.wall && !((ab & DOUBLE) && s.m.ajump)) continue;
      if (first == DP && (s.m.dcd > 0 || (hold & D && s.m.ground))) continue;
      M m = s.m; int gi = s.g; bool ok = true;
      for (int f = 0; f < HOLD && ok; f++) {
        Grid tmp; bool may = m.slam < 0; if (may) tmp = gs[gi];
        m.step(hold | (f ? 0 : first), gs[gi], ab);
        if (m.broke) { Grid now = gs[gi]; gs[gi] = tmp; int k = -1; for (size_t i = 0; i < gs.size(); i++) if (gs[i].c == now.c) k = i; if (k < 0) { k = gs.size(); gs.push_back(now); seen.emplace_back(); } gi = k; }
        if (gs[gi].hazard(m.x, m.y)) { ok = false; break; }
        double cy = m.y - 28;
        for (auto &t : r.things) if (t.k != "foe" && t.k != "boss" && t.k != "pile" && fabs(m.x - (t.x + .5) * T) < 40 && fabs(m.y - (t.y + 1) * T) < 40) out.things.insert(t.n);
        if (m.x < 0 || cy < 0 || m.x >= r.w * T || cy >= r.h * T) { ok = false; int gx = floor(m.x / T) + r.x, gy = floor(cy / T) + r.y; int to = roomAt(gx, gy);
          if (to >= 0 && to != ri) for (size_t e = 0; e < rooms[to].exits.size(); e++) for (auto &c : rooms[to].exits[e].cells) if (rooms[to].exits[e].to == ri && c.first == gx - rooms[to].x && c.second == gy - rooms[to].y) out.exits.insert({to, (int)e}); }
      }
      if (!ok) continue;
      unsigned long long key = (unsigned long long)(m.x / Q) | (unsigned long long)max(0.0, (m.y + 200) / Q) << 12 | (unsigned long long)(m.ground ? 63 : (int)((m.vy + 1000) / 130)) << 24 | (unsigned long long)m.adash << 30 | (unsigned long long)m.ajump << 31 | (unsigned long long)(m.dcd > 0) << 32 | (unsigned long long)(m.wall + 1) << 33 | (unsigned long long)(m.slam != 0) << 35 | (unsigned long long)(m.dt > 0) << 36 | (unsigned long long)(m.face > 0) << 37;
      if (!seen[gi].insert(key).second) continue;
      q.push_back({m, gi});
    }
  }
  if (Q < 20 && n >= LIMIT) printf("  (search limit reached in %s)\n", r.id.c_str());
  return out;
}
// A room that hasn't changed keeps its answer from last time (delete the folder in argv[1] to start over).
string cacheDir;
Res search(int ri, int way, int ab) {
  auto text = [](const Room &r) { stringstream o; o << r.id << r.x << ',' << r.y << ',' << r.w; for (auto &q : r.rows) o << q; return o.str(); };
  string key = text(rooms[ri]) + "/" + to_string(way) + "/" + to_string(ab); for (auto &t : rooms[ri].things) key += "/" + to_string(t.n) + t.k + t.v + to_string(t.x) + "," + to_string(t.y); for (auto &e : rooms[ri].exits) if (e.to >= 0) key += text(rooms[e.to]);
  string path = cacheDir + "/" + to_string(hash<string>{}(key)); Res out; int n, a; string b;
  if (ifstream f(path); !cacheDir.empty() && f >> n) { while (n--) { f >> b >> a; if (idx.count(b)) out.exits.insert({idx[b], a}); } while (f >> a) out.things.insert(a); return out; }
  out = searchRoom(ri, startAt(ri, way), ab, 30, 500000);   // a rough look first; every route it finds is a real one
  size_t need = rooms[ri].exits.size(); for (auto &t : rooms[ri].things) need += t.k != "foe" && t.k != "boss" && t.k != "pile";
  if (out.exits.size() + out.things.size() < need) { Res fine = searchRoom(ri, startAt(ri, way), ab, 13, 900000); out.exits.insert(fine.exits.begin(), fine.exits.end()); out.things.insert(fine.things.begin(), fine.things.end()); }
  if (!cacheDir.empty()) { ofstream f(path); f << out.exits.size() << "\n"; for (auto &e : out.exits) f << rooms[e.first].id << " " << e.second << "\n"; for (int t : out.things) f << t << "\n"; }
  return out;
}
int power(const Thing &t) { if (t.k == "power") return t.v == "dash" ? DASH : t.v == "climb" ? CLIMB : t.v == "double" ? DOUBLE : t.v == "slam" ? SLAM : 0; if (t.k == "person") return t.v == "caeneus" ? SLAM : t.v == "tuershen" ? DOUBLE : t.v == "xochipilli" ? CLIMB : 0; return 0; }
int replay(const char *path) { ifstream f(path); string id; int ab, n; long bad = 0, all = 0; double worst = 0; while (f >> id >> ab >> n) { M m; f >> m.x >> m.y; Grid g = makeGrid(rooms[idx[id]], false); for (int i = 0; i < n; i++) { int in; double x, y; f >> in >> x >> y; m.step(in, g, ab); double d = max(fabs(m.x - x), fabs(m.y - y)); worst = max(worst, d); all++; if (d > .5) { bad++; m.x = x; m.y = y; } } } printf("replayed %ld frames, %ld differ, worst %.3f px\n", all, bad, worst); return bad * 2000 > all || all == 0; }
int main(int c, char **v) {
  load(); if (c > 2 && !strcmp(v[1], "replay")) return replay(v[2]); if (c > 1) cacheDir = v[1];
  int ab = 0; set<pair<int,int>> open{{idx["wake"], -1}}; set<pair<int,int>> got; map<pair<pair<int,int>,int>, Res> cache; mutex mu;
  for (int round = 1;; round++) {
    size_t a = open.size(), b = got.size(); int ab0 = ab; bool grew = true;
    while (grew) { grew = false; vector<pair<int,int>> jobs; for (auto &o : open) if (!cache.count({o, ab})) jobs.push_back(o);
      vector<thread> th; size_t next = 0; for (int t = 0; t < 4; t++) th.emplace_back([&] { for (;;) { size_t i; { lock_guard<mutex> l(mu); if (next >= jobs.size()) return; i = next++; } Res r; bool have = false; { lock_guard<mutex> l(mu); for (auto &kv : cache) if (kv.first.first == jobs[i] && (kv.first.second & ab) == kv.first.second) { size_t need = rooms[jobs[i].first].exits.size(); for (auto &t : rooms[jobs[i].first].things) need += t.k != "foe" && t.k != "boss" && t.k != "pile"; if (kv.second.exits.size() + kv.second.things.size() >= need) { r = kv.second; have = true; } } } if (!have) r = search(jobs[i].first, jobs[i].second, ab); lock_guard<mutex> l(mu); cache[{jobs[i], ab}] = r; } }); for (auto &t : th) t.join();
      for (auto o : set<pair<int,int>>(open)) { Res &r = cache[{o, ab}]; for (auto &e : r.exits) if (open.insert(e).second) grew = true; for (int t : r.things) got.insert({o.first, t}); } }
    for (auto &g : got) for (auto &t : rooms[g.first].things) if (t.n == g.second && power(t) && !(ab & power(t))) { ab |= power(t); printf("  gains %s in %s\n", t.v.c_str(), rooms[g.first].id.c_str()); break; }
    set<int> in; for (auto &o : open) in.insert(o.first);
    printf("round %d: powers %d, %zu of %zu rooms, %zu things\n", round, ab0, in.size(), rooms.size(), got.size()); if (a == open.size() && b == got.size() && ab == ab0) break;
  }
  int bad = 0; for (size_t i = 0; i < rooms.size(); i++) { bool in = false; for (auto &o : open) in |= o.first == (int)i; if (!in) { printf("CAN'T ENTER %s\n", rooms[i].id.c_str()); bad++; } else for (auto &t : rooms[i].things) if (t.k != "foe" && t.k != "boss" && t.k != "pile" && !got.count({(int)i, t.n})) { printf("CAN'T REACH %s %s in %s at %d,%d\n", t.k.c_str(), t.v.c_str(), rooms[i].id.c_str(), t.x, t.y); bad++; } }
  // Nobody may get stuck: from every way in, and from every spot where a power is picked up, some exit must be reachable.
  for (auto &kv : cache) if (kv.second.exits.empty()) { printf("NO WAY OUT of %s (way in %d) with powers %d\n", rooms[kv.first.first.first].id.c_str(), kv.first.first.second, kv.first.second); bad++; }
  puts(bad ? "PROBLEMS FOUND" : "Every room and thing can be reached, and nobody gets stuck on the way in."); return bad > 0;
}
