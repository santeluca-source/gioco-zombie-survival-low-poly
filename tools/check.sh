#!/bin/sh
# Compila tutti gli script e riporta gli errori
cd "$(dirname "$0")/.." && timeout 90 godot --headless --import 2>&1 | grep -A2 -E "SCRIPT ERROR|SHADER ERROR|^ERROR|WARNING" | cut -c1-230
