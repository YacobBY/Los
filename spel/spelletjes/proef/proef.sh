#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Alle proeven van de losse spelletjes, vier tegelijk:   spel/spelletjes/proef/proef.sh [map van het spel]
cd "${1:-$(dirname "${BASH_SOURCE[0]}")/../..}" || exit 1
draai() { local u; u=$(timeout 40 nice -n 10 godot --headless --path . --script res://spelletjes/proef/speel.gd -- "$@" 2>&1); local c=$?; if echo "$u" | grep -qE 'SCRIPT ERROR|Parse Error'; then c=1; fi
  [ $c = 0 ] && echo "goed  $*" || { echo "FOUT  $* (code $c)"; echo "$u" | grep -E -A3 'SCRIPT ERROR|FOUT|GEDAAN|ERROR:' | head -${REGELS:-14}; }; }
export -f draai
printf '%s\n' "zinnen" "bord" "vissen" "trap goed" "trap stem" "trap stil" "trap vinger" "molen goed" "molen stem" "molen stil" "molen vinger" | xargs -P 4 -I{} bash -c 'draai {}'
