#!/bin/sh
# Prove delle regole senza grafica, a gruppi paralleli: tests/logic.sh [gruppi]
cd "$(dirname "$0")/.."; T=$(mktemp -d); for g in ${*:-moto rifugi lotta casa vita}; do (XDG_DATA_HOME=$T/$g timeout 110 godot --headless --path . -- --prova res://tests/logic.gd $g >$T/$g.log 2>&1; echo "$g uscita $?" >>$T/$g.log) & done; wait
for g in ${*:-moto rifugi lotta casa vita}; do grep -vE "^$|Godot Engine|ObjectDB|at: cleanup|resources still|at: clear" $T/$g.log | cut -c1-230 | awk '!s[$0]++' | head -70; done
