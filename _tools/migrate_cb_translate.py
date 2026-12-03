#!/usr/bin/env python3
"""Build _data/locale/<lang>.yml from CB-Translate's translations.yml.

CB-Translate keeps strings as folder -> file -> field -> {en, es, de}.
This script matches each key of _data/locale/en.yml to a CB-Translate entry
by its English text (HTML entities, tags, case, trailing punctuation and
whitespace are ignored). When several entries have the same English text,
the one from a file that uses the key wins. Keys without a match are left
out (the site falls back to English); they are listed on stdout.

Usage:
    curl -sLO https://raw.githubusercontent.com/CollectionBuilder/cb-translate/main/_data/translations.yml
    python3 _tools/migrate_cb_translate.py translations.yml es de
"""
import glob
import html
import json
import os
import re
import sys

import yaml

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOCALE = os.path.join(ROOT, '_data', 'locale')
# Fragments of a phrase (" home", " Search"): a match on the bare word would give
# a wrong or half-translated phrase, so they are never migrated.
SKIP = {'org_home_suffix', 'advanced_short_suffix'}


def norm(s):
    s = html.unescape(str(s))
    s = re.sub(r'<[^>]+>', ' ', s)
    s = s.replace('»', '').replace('«', '')
    s = re.sub(r'\s+', ' ', s).strip().lower()
    return s.rstrip(' :.…')


def flatten(tree, path=()):
    """Yield (folder/file, field, {lang: text}) for every leaf with an `en` entry."""
    for k, v in tree.items():
        if isinstance(v, dict) and 'en' in v and isinstance(v['en'], (str, int)):
            yield '/'.join(path), k, v
        elif isinstance(v, dict):
            yield from flatten(v, path + (k,))


def key_files():
    """key -> template files that use it."""
    used = {}
    for p in glob.glob(os.path.join(ROOT, '_includes', '**', '*.html'), recursive=True) + \
             glob.glob(os.path.join(ROOT, '_layouts', '**', '*.html'), recursive=True):
        rel = os.path.relpath(p, ROOT)
        for m in re.finditer(r'\bt\.([a-z_0-9]+)', open(p, encoding='utf-8').read()):
            used.setdefault(m.group(1), set()).add(rel)
    return used


def main(src, langs):
    tr = yaml.safe_load(open(src, encoding='utf-8'))
    en = yaml.safe_load(open(os.path.join(LOCALE, 'en.yml'), encoding='utf-8'))
    en_lines = open(os.path.join(LOCALE, 'en.yml'), encoding='utf-8').read().split('\n')
    used = key_files()
    index = {}
    for path, field, v in flatten(tr):
        index.setdefault(norm(v['en']), []).append((path, field, v))
    # key -> matched entry
    match = {}
    for key, text in en.items():
        if not isinstance(text, str) or key in SKIP:
            continue
        cands = index.get(norm(text), [])
        if not cands:
            continue
        pref = [c for c in cands if any(f.endswith(c[0]) for f in used.get(key, []))]
        match[key] = (pref or cands)[0]
    for lang in langs:
        out = [
            '# %s interface text, migrated from CB-Translate' % lang,
            '# (https://github.com/CollectionBuilder/cb-translate) by _tools/migrate_cb_translate.py.',
            '# Keys not listed here fall back to English; see en.yml for the full list.',
            '',
        ]
        n = 0
        section = None
        body = []
        # keep en.yml's section comments, but only for sections that get content
        for line in en_lines[en_lines.index(next(l for l in en_lines if l.startswith('# ====='))):]:
            m = re.match(r'^([a-z_0-9]+): ', line)
            if line.startswith('# '):
                if line.startswith('# ====='):
                    continue
                if not line.startswith('#   ') and ':' not in line[:3]:
                    # section title lines sit between ===== lines
                    section = line
                continue
            if not m:
                continue
            k = m.group(1)
            if k in match and lang in match[k][2] and match[k][2][lang]:
                val = ' '.join(str(match[k][2][lang]).split())
                if section:
                    body.append('')
                    body.append('# ' + section[2:])
                    section = None
                body.append('%s: %s' % (k, json.dumps(val, ensure_ascii=False)))
                n += 1
        open(os.path.join(LOCALE, lang + '.yml'), 'w', encoding='utf-8').write('\n'.join(out + body) + '\n')
        missing = [k for k in en if isinstance(en[k], str) and not (k in match and match[k][2].get(lang))]
        print('%s: %d of %d keys translated, %d left to English' % (lang, n, len(en), len(missing)))
        print('  missing: ' + ', '.join(missing))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2:] or ['es', 'de'])
