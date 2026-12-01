"""Inventory literal UI declarations; matches are candidates, not feature parity.

Usage: python scripts/inventory_source_controls.py /path/to/upload-directory
The upload directory is deliberately not included in the repository.
"""
from __future__ import annotations
import csv
import hashlib
import re
import sys
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[1]
uploads = Path(sys.argv[1]) if len(sys.argv) > 1 else Path('/tmp/arena-coding-uploads')
sources = [('Pin.Reta', 'pin.reta.txt'), ('Backtrack', 'backtrack_v1.7c.txt'), ('Tomboy', 'tomboy_hook_2.txt')]
methods = ['AddToggle','AddSlider','AddDropdown','AddList','AddButton','AddInput','AddColorPicker','AddColor','AddKeyPicker','AddBind','Toggle','Slider','Dropdown','MultiBox','TextBox','Button','Colorpicker','ColorPicker','Keybind','toggle','slider','dropdown','multibox','textbox','button','colorpicker','keybind']
call_re = re.compile(r':(' + '|'.join(sorted(methods, key=len, reverse=True)) + r')\s*\(\s*(?:(?P<q>[\'"])(?P<id>[^\'"\n]*)(?P=q)\s*,\s*)?\{')
field_re = re.compile(r'''(?i)\b(name|text|title|flag)\s*=\s*(["'])(.*?)\2''', re.S)

def declarations(path):
    data = path.read_text(encoding='utf-8', errors='replace')
    # Blank comments without changing offsets. Long comments are uncommon in UI blocks.
    cleaned = re.sub(r'--\[\[.*?\]\]', lambda m: re.sub(r'[^\n]', ' ', m.group()), data, flags=re.S)
    cleaned = re.sub(r'--[^\n]*', lambda m: ' ' * len(m.group()), cleaned)
    result = []
    for m in call_re.finditer(cleaned):
        # Collect only top-level fields, ignoring callback bodies and nested tables.
        start = m.end(); i = start; depth = 1; quote = None; escaped = False
        while i < len(cleaned) and depth:
            ch = cleaned[i]
            if quote:
                if escaped: escaped = False
                elif ch == '\\': escaped = True
                elif ch == quote: quote = None
            elif ch in "\"'": quote = ch
            elif ch == '{': depth += 1
            elif ch == '}': depth -= 1
            i += 1
        block = cleaned[start:i-1] if depth == 0 else cleaned[start:start+800]
        # Options values in real inputs precede callbacks; don't pull fields from callback code.
        block = re.split(r'(?i)\bcallback\s*=', block, maxsplit=1)[0]
        fields = {}
        for f in field_re.finditer(block): fields.setdefault(f.group(1).lower(), f.group(3).strip())
        name = fields.get('name') or fields.get('text') or fields.get('title') or ''
        flag = fields.get('flag') or m.group('id') or ''
        # Ignore unidentifiable argument templates; retain named/flagged declarations.
        if not name and not flag: continue
        result.append(dict(method=m.group(1), name=name, flag=flag, line=data.count('\n', 0, m.start())+1))
    return data, result

def norm(s): return re.sub(r'[^a-z0-9]+', '', s.lower())
generic = {norm(x) for x in ['enabled','enable','color','colour','size','opacity','transparency','position','speed','distance','height','width','outline','name','text','font','style','volume','type','mode','value','toggle','keybind','test','reset','default','scale','range']}
current_data, current = declarations(root/'gamesense_combined.lua')
flag_map, name_map = {}, {}
for c in current:
    if c['flag']: flag_map.setdefault(norm(c['flag']), []).append(c)
    if c['name'] and norm(c['name']) not in generic and len(norm(c['name'])) >= 5: name_map.setdefault(norm(c['name']), []).append(c)
rows = []
source_info = []
for label, filename in sources:
    path = uploads/filename
    data, controls = declarations(path)
    counts = Counter()
    for c in controls:
        flag, name = norm(c['flag']), norm(c['name'])
        candidates = flag_map.get(flag, []) if flag and len(flag)>=5 else []
        status = 'same flag candidate' if candidates else ''
        if not candidates and name and name not in generic and len(name)>=5:
            candidates = name_map.get(name, [])
            if candidates: status = 'same name candidate'
        if not candidates: status = 'no exact candidate'
        counts[status] += 1
        rows.append({'source':label, 'source_file':filename, 'source_line':c['line'], 'control_type':c['method'], 'source_name':c['name'], 'source_flag_or_id':c['flag'], 'match_status':status, 'candidate_current_controls':'; '.join(f"{x['name'] or x['flag']} [{x['flag']}] (line {x['line']})" for x in candidates[:6]) + (f"; +{len(candidates)-6} more" if len(candidates)>6 else '')})
    source_info.append((label,filename,len(controls),counts,hashlib.sha256(path.read_bytes()).hexdigest()))
output = root/'docs/source-control-inventory.csv'
with output.open('w',newline='',encoding='utf-8') as f:
    writer=csv.DictWriter(f,fieldnames=list(rows[0]),lineterminator="\n"); writer.writeheader(); writer.writerows(rows)
lines = ['# Source control inventory', '', 'This is a literal declaration inventory, **not a count of missing features** or proof of parity. Same-name/flag candidates require manual behavior review; no-exact-candidate rows can be implemented under another name, dynamically generated, deliberately excluded, or genuinely missing. Duplicates and settings are counted separately. Dynamic declarations and feature behavior without a UI declaration are not exhaustively counted.', '', 'Scope: the three requested feature scripts (Pin.Reta, Backtrack and Tomboy). Gamesense/UI/Draw/Library and the modular Targeting/Visuals/Util/UidBackend files provide UI or support code and are not separately counted as standalone feature-control sets. The experimental UI is not the current build. Source paths are shown in the CSV; row line numbers refer to the supplied original text files. The uploaded copies were available under `/tmp/arena-coding-uploads/` for this reopened review and are not checked into Git; the hashes below identify the reviewed files.', '', '| Source | Literal declarations | Same flag candidate | Same name candidate | No exact candidate |', '| --- | ---: | ---: | ---: | ---: |']
for label,filename,total,c,sha in source_info:
    lines.append(f"| {label} | {total} | {c['same flag candidate']} | {c['same name candidate']} | {c['no exact candidate']} |")
totals=Counter(r['match_status'] for r in rows)
lines += [f"| **Total** | **{len(rows)}** | **{totals['same flag candidate']}** | **{totals['same name candidate']}** | **{totals['no exact candidate']}** |", '', f"Current build: {len(current)} literal controls indexed. Matching ignores punctuation/case and deliberately excludes generic name-only matches. At most six candidates per row are displayed; multiple matches require manual disambiguation.", '', 'Full list: [source-control-inventory.csv](source-control-inventory.csv). Filter `match_status` to inspect each category. Entries without a literal name or ID, controls built through other APIs, computed names/flags, source code without UI controls, and malformed/unusual syntax are outside this automated count. The parser stops metadata extraction at the callback field and may miss fields after it. Rows should not be interpreted as confirmed missing or working. Counts across sources are not unique features.', '', '## Source checksums', '']
for label, filename, total, c, sha in source_info: lines.append(f'- {filename}: SHA-256 `{sha}`')
(root/'docs/source-control-inventory.md').write_text('\n'.join(lines)+'\n',encoding='utf-8')
print('\n'.join(lines[:14]))
