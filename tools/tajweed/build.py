"""Builds assets/quran/hafs_tajweed.json: Tanzil Uthmani text (Hafs) split into tajweed-coloured runs.

Inputs (downloaded by .github/workflows/tajweed-data.yml):
  quran-uthmani.txt                         Tanzil text the annotations were made for
  tajweed.hafs.uthmani-pause-sajdah.json    github.com/cpfair/quran-tajweed (CC BY 4.0)
Output: {"rules": [names], "ayahs": [[surah, ayah, [[ruleIndex, text], ...]], ...]}, ruleIndex 0 = plain.
"""
import json
import sys

text_path, ann_path, out_path = sys.argv[1:4]

verses = {}
order = []
with open(text_path, encoding="utf-8-sig") as f:
    for line in f:
        line = line.rstrip("\n").rstrip("\r")
        if not line or line.startswith("#"):
            continue
        s, a, t = line.split("|", 2)
        key = (int(s), int(a))
        verses[key] = t
        order.append(key)
assert len(order) == 6236, len(order)

anns = {(x["surah"], x["ayah"]): x["annotations"] for x in json.load(open(ann_path, encoding="utf-8"))}
rules = [""] + sorted({a["rule"] for v in anns.values() for a in v})
idx = {r: i for i, r in enumerate(rules)}

basmala = verses[(1, 1)]
out = []
stripped = 0
for key in order:
    s, a = key
    t = verses[key]
    marks = [0] * len(t)
    for an in anns.get(key, []):
        for i in range(an["start"], min(an["end"], len(t))):
            marks[i] = idx[an["rule"]]
    cut = 0
    if a == 1 and s not in (1, 9) and t.startswith(basmala):
        cut = len(basmala)
        while cut < len(t) and t[cut] == " ":
            cut += 1
        stripped += 1
    t, marks = t[cut:], marks[cut:]
    runs = []
    for ch, m in zip(t, marks):
        if runs and runs[-1][0] == m:
            runs[-1][1] += ch
        else:
            runs.append([m, ch])
    out.append([s, a, runs])

json.dump({"rules": rules, "ayahs": out}, open(out_path, "w", encoding="utf-8"), ensure_ascii=False, separators=(",", ":"))
print("ayahs", len(out), "rules", rules, "basmala stripped", stripped)
