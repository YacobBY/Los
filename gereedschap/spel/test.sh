#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven, naast elkaar:  gereedschap/spel/test.sh        ongeveer tien tellen
#   scripts      elk script laadt zonder fout
#   leestekst    alles wat een kind leest past bij AVI-1, en alles wat klinkt heeft een opname
#   spelletjes   de vier losse spelletjes (spelletjes/proef/proef.sh)
#   goed stem stil vinger terug     elk hoofdstukje van begin tot eind: het oor verstaat het, het verstaat niets, het kind zegt niets, er is geen microfoon
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."; L=tmp/proef; mkdir -p $L
[ -d spel/.godot ] || timeout 100 godot --headless --path spel --import > $L/import.log 2>&1
draai() { local n="$1"; shift; timeout 45 godot --headless --path spel "$@" > $L/$n.log 2>&1; local c=$?; if grep -qE 'SCRIPT ERROR|Parse Error' $L/$n.log; then c=1; fi; [ $c = 0 ] && echo "goed  $n" || { echo "FOUT  $n"; grep -E -A2 'SCRIPT ERROR|MIS |GEEN OPNAME|GEEN GELUID|VAST|LEESTEKST:' $L/$n.log | head -14; }; return $c; }
P=(); draai scripts --script res://tests/lees_alles.gd & P+=($!); draai leestekst --script res://tests/leestekst.gd & P+=($!)
for n in $(ls spel/verhaal/hoofdstuk*.gd | grep -oE "[0-9]+"); do for h in goed stem stil vinger terug; do draai "$h-$n" --script res://tests/speel.gd -- $h $n & P+=($!); done; done
spel/spelletjes/proef/proef.sh > $L/spelletjes.log 2>&1 & S=$!
f=0; for p in "${P[@]}"; do wait "$p" || f=1; done; wait $S; if grep -q "^FOUT" $L/spelletjes.log || [ "$(grep -c "^goed" $L/spelletjes.log)" -lt 11 ]; then cat $L/spelletjes.log; f=1; else echo "goed  spelletjes ($(grep -c "^goed" $L/spelletjes.log))"; fi
[ $f = 0 ] && echo "ALLES GOED" || echo "ER IS IETS MIS"; exit $f
