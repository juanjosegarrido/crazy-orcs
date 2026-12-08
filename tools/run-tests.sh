#!/usr/bin/env bash
# Lanza los tests GUT en headless (tests/unit y tests/scenes, según .gutconfig.json).
# Uso: tools/run-tests.sh [opciones extra de GUT, p. ej. -gselect=test_smoke.gd]
# Godot: variable GODOT o la ruta por defecto de este equipo.
set -euo pipefail
GODOT="${GODOT:-/c/Users/juanj/Godot/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")/.."

# Importa recursos y registra class_name antes de los tests (necesario en un clon limpio).
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true

exec "$GODOT" --headless --path . -s addons/gut/gut_cmdln.gd -gexit "$@"
