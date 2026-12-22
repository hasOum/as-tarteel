"""Builds assets/quran/<riwayah>.json from the King Fahd Complex (KFGQPC) data files.

Usage: python3 tools/quran/build_text.py QaloonData_v10.json assets/quran/qalun.json
Source: https://github.com/thetruetruth/quran-data-kfgqpc (qaloon/data, warsh/data, hafs/data).

The verse text is copied as published; only spaces around a verse are trimmed.
Output: [[surah, verse number in this riwayah, first page, text], ...] in mushaf order.
"""
import json
import sys

src, out = sys.argv[1:3]
with open(src, encoding='utf-8-sig') as f:
    data = json.load(f)
rows = [
    # A verse that runs over two pages has a page such as "85-86": it is shown on the first one.
    [a.get('sura_no', a.get('sora')), a['aya_no'], int(str(a['page']).split('-')[0]), a['aya_text'].strip()]
    for a in data
]
with open(out, 'w', encoding='utf-8') as f:
    json.dump(rows, f, ensure_ascii=False, separators=(',', ':'))
