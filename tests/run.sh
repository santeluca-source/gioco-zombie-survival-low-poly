#!/bin/sh
# uso: tests/run.sh tests/shots.gd [opzioni di godot]
t=$1; shift; cd "$(dirname "$0")/.." && xvfb-run -a -s "-screen 0 1600x900x24" godot --path . --audio-driver Dummy --resolution 1600x900 "$@" -- --prova "res://$t" $GRUPPO 2>&1 | grep -v '^$'
