"""Index static ESP control declarations in the standalone build.

This is a navigation aid, not a complete runtime feature registry: computed
flags are included as templates and dynamically created controls may be missed.
"""
import csv
import re
from pathlib import Path

root = Path(__file__).resolve().parents[1]
source = (root / 'gamesense_combined.lua').read_text().splitlines()
result = []
for line_number, line in enumerate(source, 1):
    match = re.search(r'Flag\s*=\s*"((?:esp(?:_|\b)|npc_|corpse_esp|world_esp_|world_(?:font|custom_size|size|icon|name|distance|outline|color|opacity|corpse)_)[^"]*)"', line)
    if not match:
        continue
    flag = match.group(1)
    suffix = line[match.end():].lstrip()
    computed = suffix.startswith('..')
    name = re.search(r'(?:Name|Message)\s*=\s*"([^"]*)"', line)
    methods = re.findall(r':(Toggle|Slider|Dropdown|MultiBox|TextBox|ColorPicker|Keybind)\s*\(', line[:match.start()])
    result.append({'line': line_number, 'type': methods[-1] if methods else '', 'label': name.group(1) if name else '', 'flag': flag + ('<computed>' if computed else ''), 'source': line.strip()})
with (root / 'docs/esp-control-inventory.csv').open('w', encoding='utf-8', newline='') as f:
    writer = csv.DictWriter(f, fieldnames=['line', 'type', 'label', 'flag', 'source'], lineterminator='\n')
    writer.writeheader(); writer.writerows(result)
print(f'Indexed {len(result)} ESP-related literal declarations/templates')
