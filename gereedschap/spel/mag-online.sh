#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# mag-online.sh: houdt een push tegen die verder gaat dan de eigenaar goedvond (eerst hoofdstukje 1 tot en met 5; sinds de avond van 1 januari 2027 alles: hoofdstukje 1 tot en met 20 en de spelletjes).
#   Aanzetten:  ln -s ../../gereedschap/spel/mag-online.sh .git/hooks/pre-push          Zegt hij ja tegen meer, verander dan MAG hieronder.
MAG=20
while read -r _ h _ _; do
  [[ "$h" =~ ^0+$ ]] && continue
  for f in $(git ls-tree -r --name-only "$h" spel/verhaal | grep -oE 'hoofdstuk[0-9]+\.gd' | grep -oE '[0-9]+'); do [ "$f" -gt "$MAG" ] && { echo "NIET VERSTUURD: hoofdstukje $f mag nog niet online. Verstuur de tak uitgave: git push origin uitgave:main" >&2; exit 1; }; done
done
exit 0
