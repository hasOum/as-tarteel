#!/usr/bin/env python3
"""Builds assets/quran/similar.json: the similar verses (mutashabihat) library.

Source: github.com/ahmadjz/quran-mutashabihat, export/mutashabihat.json (relationship data and citations, CC0 1.0).
Only verse numbers, word positions and book references are taken from it. The Quran text shown in the app is
always the app's own King Fahd Complex text, which this script reads and never writes.

The source counts verses and words in Hafs. Positions are carried to Warsh and Qalun by lining up the words of
each surah, since the verses are divided differently there.

Usage: python3 tools/similar/build.py mutashabihat.json assets/quran
"""
import json
import re
import sys
from difflib import SequenceMatcher

# The books the source cites (named in lib/logic/similar.dart).
BOOKS = ['durra', 'burhan', 'milak', 'kashf-al-maani']


def words(text):
    """The words of a verse, split as the app splits them (lib/logic/similar.dart): without the verse number."""
    return re.split(r'[ \u00a0]+', text.rsplit('\u00a0', 1)[0].strip())


def bare(w):
    """Consonants only, for lining words up between spellings and riwayat."""
    w = re.sub('[ىیئؤ]', 'ي', w)
    return ''.join(c for c in w if '\u0628' <= c <= '\u064a' and c not in 'ـي')


def is_word(w):
    return any('\u0621' <= c <= '\u064a' or c == 'ٱ' for c in w)


def runs(ns):
    out = []
    for n in sorted(set(ns)):
        if out and out[-1][1] == n - 1:
            out[-1][1] = n
        else:
            out.append([n, n])
    return out


def positions(ranges):
    return [n for a, b in ranges or [] for n in range(a, b + 1)]


def book(source_id):
    """The source gives one book several ids (book-<hash>), one for each place it is quoted from."""
    return next(b for b in BOOKS if source_id == b or source_id.startswith(b + '-'))


def main(src, folder):
    data = json.load(open(src, encoding='utf-8'))
    text = {r: json.load(open(f'{folder}/{r}.json', encoding='utf-8')) for r in ('hafs', 'warsh', 'qalun')}

    # Every word of each surah: (verse id, position in the verse, consonants).
    stream = {}
    for r, ayahs in text.items():
        s = stream[r] = {}
        for i, a in enumerate(ayahs):
            for j, w in enumerate(words(a[3])):
                if is_word(w):
                    s.setdefault(a[0], []).append((i + 1, j, bare(w)))
    full = {r: {s: ' '.join(w[2] for w in ws) for s, ws in stream[r].items()} for r in stream}

    # Hafs word -> the same word in the other riwayat.
    carry = {'hafs': {(w[0], w[1]): (w[0], w[1]) for ws in stream['hafs'].values() for w in ws}}
    for r in ('warsh', 'qalun'):
        m = carry[r] = {}
        for s, hw in stream['hafs'].items():
            ow = stream[r][s]
            blocks = SequenceMatcher(None, [w[2] for w in hw], [w[2] for w in ow], autojunk=False).get_opcodes()
            for op, a, b, c, d in blocks:
                if op == 'equal' or (op == 'replace' and b - a == d - c):
                    for k in range(b - a):
                        m[hw[a + k][:2]] = ow[c + k][:2]

    hafs_id = {(a[0], a[1]): i + 1 for i, a in enumerate(text['hafs'])}
    groups = []
    lost = {'warsh': 0, 'qalun': 0}
    for e in data['entries']:
        cited = {book(s['id']) for s in e['sources'] if s['type'] == 'book'}
        out = {'id': e['id'], 'src': [b for b in BOOKS if b in cited]}
        for r in text:
            members = []
            for m in e['members']:
                s, a = map(int, m['ayah'].split(':'))
                i = hafs_id[s, a]
                pos = [j for v, j, _ in stream['hafs'][s] if v == i]  # source word n is pos[n - 1]
                tokens = m['ayah_text_uthmani'].split()
                tokens = [t for t in tokens if is_word(t)]
                skip = len(tokens) - len(pos)  # the source's first verses may open with the basmala (4 words)
                assert skip in (0, 4), (m['ayah'], len(tokens), len(pos))
                # A source word can be two words of the text (37:130): word n -> its positions.
                at, extra = {}, 0
                for p in sorted(m['passage_words'], key=lambda p: p['word']):
                    k = p['word'] - 1 + extra
                    n = sum(is_word(t) for t in p['tokens'])
                    at[p['word']] = pos[k:k + n]
                    extra += n - 1
                    here = ''.join(words(text['hafs'][i - 1][3])[j] for j in at[p['word']])
                    assert bare(''.join(p['tokens'])) == bare(here), (m['ayah'], p, here)  # the same words in both texts
                take = lambda rs: [carry[r].get((i, j)) for n in positions(rs) for j in at[n]]
                show, diff = take(m['ranges']), take(m.get('diff'))
                if r != 'hafs' and None in show:
                    lost[r] += 1
                by = {}
                for w in show:
                    if w:
                        by.setdefault(w[0], [[], []])[0].append(w[1])
                for w in diff:
                    if w:
                        by[w[0]][1].append(w[1])
                if not by:
                    continue
                parts = [[v, runs(p), runs(d)] for v, (p, d) in sorted(by.items())]
                # Whether these words are found in one surah only (so "which surah?" has one answer).
                said = ' '.join(w[2] for w in stream[r][s] if w[0] in by and w[1] in by[w[0]][0])
                only = [x for x, f in full[r].items() if f' {said} ' in f' {f} '] == [s]
                members.append([parts, 1 if only else 0])
            out[r[0]] = members
        if all(len(out[k]) > 1 for k in 'hwq'):
            groups.append(out)
    result = {'version': data['version'], 'groups': groups}
    with open(f'{folder}/similar.json', 'w', encoding='utf-8') as f:
        json.dump(result, f, ensure_ascii=False, separators=(',', ':'))
    print(len(groups), 'groups of', len(data['entries']), '| members not fully carried:', lost)


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2])
