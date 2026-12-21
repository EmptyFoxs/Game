#!/usr/bin/env bash
# Run with Godot 4.8, Python 3.10+, Bash. No account or saved hero required.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
project=$(cd "${1:?Pass the drumir-src directory as the first argument}" && pwd)
test -f "$project/world.tscn" || { echo "Missing world.tscn in $project"; exit 1; }
out=${2:-"$(mktemp -d)"}
mkdir -p "$out"
out=$(cd "$out" && pwd)
echo "Results directory $out"
godot --version
godot --headless --path "$project" --editor --import > "$out/import.log" 2>&1
# Each process has an isolated config, no access to existing game progress.
simulate() {
 local job=$1 label=$2 rate=$3 options=$4
 export XDG_DATA_HOME="$out/scratch-$job"
 mkdir -p "$XDG_DATA_HOME"
 godot --headless --path "$project" --fixed-fps 60 --script "$here/stand.gd" --    "$job" "$out/$label$job.jsonl" 0 10 "$rate" "$options" > "$out/$label$job.log" 2>&1
 if grep -E 'ERROR:|SCRIPT ERROR|FAIL ' "$out/$label$job.log"; then exit 1; fi
}
pids=()
for job in 0 1 2; do
 (
   simulate "$job" sixty 60 long
   simulate "$job" thirty 30 long
   simulate "$job" spread 60 long-spread
   python3 - "$out" "$job" <<'PY'
from pathlib import Path
import json,sys
out,j=Path(sys.argv[1]),sys.argv[2]
cases=[json.loads(row) for row in (out/f'sixty{j}.jsonl').read_text().splitlines()]
assert len(cases)==1092
winners=[]
for mode in range(3):
 for path in sorted({r['path'] for r in cases}):
  options=[r for r in cases if r['mode']==mode and r['path']==path and r['ids']]
  assert len(options)==90
  winners.append(max(sorted(options,key=lambda v:v['ids']),key=lambda v:v['damage']))
(out/f'optimal{j}.json').write_text(json.dumps(winners))
PY
   simulate "$job" chosen 60 passive-winning
 ) &
 pids+=("$!")
done
for pid in "${pids[@]}"; do wait "$pid"; done
python3 - "$out" <<'PY'
from pathlib import Path
from statistics import median
import json,sys
out=Path(sys.argv[1])
def key(x):return x['mode'],x['path'],tuple(x['ids']),tuple(x['trait_ids'])
def read(label,count):
 rows=sorted([json.loads(row) for j in range(3) for row in (out/f'{label}{j}.jsonl').read_text().splitlines()],key=key)
 assert len(rows)==len({key(x) for x in rows})==count
 return rows
def save(name,items):
 (out/name).write_text(json.dumps(items,separators=(',',':')))
a=read('sixty',3276)
b=read('thirty',3276)
c=read('spread',1092)
d=read('chosen',540)
for fname,data in [('all60.json',a),('all30.json',b),('spread60.json',c)]:save(fname,data)
reference={key(v):v for v in a}
passives=[]
for mode in range(3):
 for path in range(12):
  options=[v for v in d if v['path']==path and v['mode']==mode]
  base=next(v for v in options if key(v) in reference)
  assert len(options)==15 and base['damage']==reference[key(base)]['damage']
  win=max(options,key=lambda v:(v['damage'],v['trait_ids']==base['trait_ids'],v['mana'],int(2 in v['trait_ids']),int(6 in v['trait_ids'])))
  ties=[v['trait_ids'] for v in options if v['damage']==win['damage']]
  passives.append(dict(mode=mode,path=path,win=win,base=base,ties=ties,all=options))
save('passive60.json',passives)
print('branch   mode    actives       damage/s   first 3 s   casts')
for label,group in [('boss',a),('close',a),('finish',a),('wide',c)]:
 mode={'boss':0,'close':1,'finish':2,'wide':1}[label]
 for path in range(12):
  record=max((x for x in group if x['path']==path and x['mode']==mode and x['ids']),key=lambda x:x['damage'])
  print(f"{path:6d}   {label:7} {str(record['ids']):13} {record['damage']/20:8.2f}    {record['burst']:6}     {record['casts']}")
delta=[abs(100*(x['damage']/y['damage']-1)) for x,y in zip(a,b) if x['ids']]
print('Absolute changes 30 to 60 Hz, percent. Median, P95, maximum',median(delta),sorted(delta)[int(.95*len(delta))],max(delta))
PY
