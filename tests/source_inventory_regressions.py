"""Validate the checked-in source-control inventory without requiring uploads."""
import csv
from pathlib import Path

root = Path(__file__).resolve().parents[1]
with (root / 'docs/source-control-inventory.csv').open(encoding='utf-8', newline='') as f:
    rows = list(csv.DictReader(f))
assert len(rows) == 1588
assert {r['source'] for r in rows} == {'Pin.Reta', 'Backtrack', 'Tomboy', 'Fallen', 'GC9'}
assert all(int(r['source_line']) > 0 and (r['source_name'] or r['source_flag_or_id']) for r in rows)
assert {r['match_status'] for r in rows} == {'same flag candidate', 'same name candidate', 'no exact candidate'}
assert all(bool(r['candidate_current_controls']) == (r['match_status'] != 'no exact candidate') for r in rows)
assert any(r['source'] == 'Pin.Reta' and r['source_flag_or_id'] == 'silentaim_enabled' for r in rows)
assert any(r['source'] == 'Tomboy' and r['source_flag_or_id'] == 'autoshoot_packet' for r in rows)
assert any(r['source'] == 'Fallen' and r['source_flag_or_id'] == 'AimAssist' for r in rows)
assert any(r['source'] == 'Backtrack' and r['source_flag_or_id'] == 'crosshair_rotation' for r in rows)
assert any(r['source'] == 'GC9' and r['source_flag_or_id'] == 'saveConfigAuto' for r in rows)
print('PASS source inventory coverage and match classification')
