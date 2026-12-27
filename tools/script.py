#!/usr/bin/env python3
"""把 script/*.txt 的劇本原稿轉成 data/story.json。格式說明在 script/0說明.txt。"""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MOOD = {'+': 'smile', '-': 'sad', '*': 'surprise', '^': 'firm', '~': 'angry', '': 'calm'}
WHO = set(re.findall(r'"(\w+)": \[', open(f'{R}/scripts/dialog.gd', encoding='utf8').read().split('const FACE_R')[0])) | {'pal'}
T, k, bad = {}, None, []
for f in sorted(glob.glob(f'{R}/script/[1-9]*.txt')):
    for n, l in enumerate(open(f, encoding='utf8'), 1):
        l = l.rstrip('\n')
        if not l.strip(): continue
        if l[0] == '#':
            k = l[1:].strip()
            if k in T: bad.append(f'{f}:{n} 代號重複 {k}')
            T[k] = []; continue
        if l[0] == '/': T[k].append(['', f'【{l[1:]}】' if not (l[1:].startswith('（') or l[1:].startswith('「')) else l[1:]]); continue
        if l[0] == '=': T[k].append(['', l[1:]]); continue
        if l[0] == '@': a, b = l.split(' ', 1); T[k].append([a, b]); continue
        m = re.match(r'(\w+?)([+\-*^~]?) (.+)$', l)
        if not m or m[1] not in WHO: bad.append(f'{f}:{n} 看不懂：{l[:40]}'); continue
        T[k].append([m[1], m[3], MOOD[m[2]]])
bad += [f'空的段落 {k}' for k, v in T.items() if not v]
if bad: sys.exit('\n'.join(bad))
json.dump(T, open(f'{R}/data/story.json', 'w', encoding='utf8'), ensure_ascii=False, indent=1)
print(len(T), '段', sum(len(v) for v in T.values()), '句', sum(len(x[1]) for v in T.values() for x in v), '字')
