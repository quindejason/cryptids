#!/bin/bash
# counter_copies.sh [Bigfoot Yeti ...] : test copies of all six maps with this branch's scripts and DevTools/CounterBench in them, without Studio.
# PULLS=0 leaves the pull-downs switched off as in the game, otherwise the copies have them on
# I = folder with closed copies end-<Map>.rbxlx, O = where they go, TC = the program of tools/test-copy in Brady's vault (cargo build --release)
R=$(cd "$(dirname "$0")/../../.." && pwd); I=${I:?folder with end-<Map>.rbxlx}; O=${O:-/tmp/cp}; TC=${TC:?the test-copy program}; mkdir -p "$O"
one(){ m=$1; w=$R/art/source/tools/.sc_$m.sh
 python3 - $R/art/source/tools/stage_copy.sh $w <<'P'
import sys
s=open(sys.argv[1]).read()
s=s.replace('cp -r "$HERE/../../../scripts/." "$T"','cp -r "$HERE/../../../scripts/." "$T"; echo "require(game.ServerStorage.DevTools.CounterBench).server()" > "$T/ServerScriptService/CounterBench.server.luau"; sed -i "s/On = 0, -- off until the next update/On = ${PULLS:-1}, --/" "$T/ReplicatedStorage/Shared/Config.luau"')
s=s.replace("if m == 'Wendigo':","if False:").replace("if m == 'Double':","if False:").replace('cp "$1" "$3.tmp";','cp "$1" "$3.tmp"; chmod u+w "$3.tmp";')
open(sys.argv[2],'w').write(s)
P
 PY=python3 bash $w $I/end-$m.rbxlx $m $O/$m.rbxlx > $O/$m.log 2>&1 && $TC $O/$m.rbxlx $O/c-$m.rbxl >> $O/$m.log 2>&1 && echo $m ok; rm -f $w; }
for m in ${@:-Bigfoot ElSilbon Krampus Yeti Double Wendigo}; do one $m & done; wait
