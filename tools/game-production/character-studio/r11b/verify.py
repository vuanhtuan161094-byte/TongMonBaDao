"""Reproduction checks for the R11 private fixture. No release or anatomy approval."""
from pathlib import Path
import csv
import json

def read(name):
    return json.loads(Path(name + '.json').read_text())

a = read('report')
assert a['bones'] == 74 and a['tested_axes'] == 222
assert a['deform'] == 60 and len(a['no_direct']) == 14
assert not a['direct_but_static'] and not a['opposite_moved']
assert a['reload_max_mm'] < .01 and a['normalization_error'] < 1e-6
assert a['unweighted'] == 0
assert max(read('limbs').values()) < .01
assert max(read('alignment').values()) < .01
depth = read('inside')
assert depth['bad_edges'] == 0
assert all(v > 0 for n,v in depth['depth_mm'].items() if n not in a['no_direct'])
for x in a['shoulders'].values():
    assert x['over_1mm'] / x['samples'] > .98 and x['opposite_peak_mm'] < .1
sweep = read('sweep')
assert [v[0] for v in sweep] == [*range(1,174),190]
assert not any(v[1] for v in sweep)
with open('JX3-R11-74Xuong.csv',encoding='utf-8-sig') as f:
    rows = list(csv.DictReader(f))
assert len(rows) == 74
print('Worst edge stretch, frame / intersections / p0.1 / p99.9 / max', max(sweep,key=lambda v:v[-1]))
