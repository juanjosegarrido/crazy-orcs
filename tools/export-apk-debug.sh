#!/usr/bin/env bash
# Exporta el preset "Android APK debug" a build/crazy-orcs-debug.apk.
# Instalar en el emulador o el móvil: adb install -r build/crazy-orcs-debug.apk
# Godot: variable GODOT o la ruta por defecto de este equipo.
set -euo pipefail
GODOT="${GODOT:-/c/Users/juanj/Godot/Godot_v4.7.2-stable_win64_console.exe}"
cd "$(dirname "$0")/.."
mkdir -p build
# Sin demonio de Gradle: si queda vivo, hereda la salida de Godot y el comando no termina nunca.
export GRADLE_OPTS="${GRADLE_OPTS:-} -Dorg.gradle.daemon=false"
exec "$GODOT" --headless --path . --export-debug "Android APK debug" build/crazy-orcs-debug.apk
