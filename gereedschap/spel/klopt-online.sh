#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Geeft de site precies wat er gemaakt is?   gereedschap/spel/klopt-online.sh <map van de bouw> <adres>      acht bestanden tegelijk, tot ze allemaal kloppen (hoogstens vijf minuten)
cd "${1:?map}" && WEB="${2:?adres}"; export WEB
een() { curl -s "$WEB/$1?x=$RANDOM$RANDOM" | cmp -s - "$1" || echo "$1"; }; export -f een
for i in $(seq 1 25); do MIS=$(find . -type f -not -path './.git/*' -not -name '.*' -printf '%P\n' | xargs -P 8 -I{} bash -c 'een "$1"' _ {}); [ -z "$MIS" ] && { echo "ONLINE GOED: $WEB/"; exit 0; }; sleep 12; done
echo "ONLINE FOUT, de site geeft iets anders voor:" $MIS; exit 1
