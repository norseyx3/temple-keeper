"""Collect the game-icons.net shapes the cards use into tools/icons.json.

Usage: python tools/fetch_icons.py path/to/@iconify-json/game-icons/icons.json
"""
import csv, json, pathlib, sys

root = pathlib.Path(__file__).resolve().parent.parent
icons = json.load(open(sys.argv[1], encoding="utf-8"))["icons"]
# Symbols drawn on frames rather than on one card.
UI = {
    "greek": "greek-temple", "norse": "thor-hammer", "egyptian": "ankh", "celtic": "triquetra",
    "mesopotamian": "stone-tablet", "japanese": "shinto-shrine", "slavic": "oak-leaf", "aztec": "aztec-calendar-sun",
    "chinese": "pagoda", "finnish": "pine-tree", "persian": "heraldic-sun", "welsh": "wyvern",
    "korean": "lotus-flower", "filipino": "sunbeams", "basque": "mountain-cave", "arthurian": "round-table",
    "might": "fist", "guile": "semi-closed-eye", "grace": "sparkles", "back": "ophanim",
}
used = set(UI.values())
for file in [*(root / "data/cards").glob("*.csv"), root / "data/bosses.csv"]:
    for row in csv.DictReader(open(file, encoding="utf-8-sig")):
        used |= {row["icon"], row["accent"]}
missing = sorted(used - icons.keys())
if missing:
    sys.exit(f"not in the icon set: {missing}")
out = {}
for name in sorted(used):
    out[name] = icons[name]["body"].replace('fill="currentColor"', "")
for key, name in UI.items():
    out["ui:" + key] = out[name]
# The seal balances a circus ball in the original; a selkie should not.
if "juggling-seal" in out:
    body = out["juggling-seal"]
    ball, seal = body[: body.index("m25.8 108.07")], body[body.index("m25.8 108.07") + len("m25.8 108.07") :]
    out["juggling-seal"] = ball[: ball.index('d="') + 3] + "M367.7 162.2" + seal
(root / "tools/icons.json").write_text(json.dumps(out, indent=0), encoding="utf-8")
print(len(out), "icons")
