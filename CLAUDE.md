# CLAUDE.md: Crazy Orcs

Plataformas 2D para Android, de desplazamiento continuo y frenético. Descripción completa y lo pendiente en `README.md`. Responde en español.

## Stack

- Godot 4.7 estándar, **GDScript con tipado estático** (`var vida: int = 3`, `func saltar() -> void:`). Nada de C#.
- Renderizador Compatibility. Viewport 1280x720 apaisado, estiramiento `canvas_items` + `expand`.
- Android: Gradle build, **AAB**, `targetSdk` y `compileSdk` **36**. Arquitectura `arm64-v8a`.

## Reglas del juego que el código debe respetar

1. El **salto** es común a todos los niveles y vive en la lógica del Orco (`OrcPhysics`, dentro de `RunSimulation`).
2. Cada **Mundo** aporta una **habilidad extra** que el Orco recibe al cargar el nivel (desde su `WorldData`). No cablees habilidades en el Orco.
3. No inventes Mundos, habilidades ni niveles: si algo no está en `README.md` o `docs/`, pregunta.
4. Vocabulario: el de `CONTEXT.md` (Mundo, Nivel, Orco, Peligro…). La arquitectura está en `docs/arquitectura.md`.

## Dónde va cada cosa

- Escenas pequeñas y compuestas, comunicadas por **señales**. Nada de `get_node("../../X")`.
- Lógica pura (física de salto calculada, reglas, puntuación, guardado) en `scripts/core/` como `RefCounted`, sin nodos.
- Datos (Mundos, niveles, modelos, pieles) como `Resource` con `class_name` en `scripts/resources/`, guardados en `.tres` y referenciados desde `data/catalogo.tres`.
- Solo tres autoloads, en `scripts/autoload/`: `SaveManager`, `GameState` y `SceneRouter`. Pregunta antes de crear otro.
- Mundos y niveles en `mundos/<id>/` (ver `mundos/README.md`).
- **Coordenadas**: la lógica y los `.tres` usan la Y hacia arriba (unidades de Kotlin). Solo `WorldSpace.to_view()` la invierte para dibujar (ADR 0003).
- Prototipos desechables en `prototypes/`. Lo que se valide se reescribe con plan y tests; no se promociona tal cual.
- Física en `_physics_process`, nunca en `_process`. Sin `print()` en bucles.
- Guardado en `user://` con `save_version`. Si cambia el formato: sube `save_version`, añade migración y un guardado de ejemplo en `tests/fixtures/saves/`.

## UI

- `ui/theme.tres` es la **única fuente visual** (asignado en el proyecto). No crees otros Theme ni sobrescribas estilos en nodos sueltos. Documenta los cambios en `ui/DESIGN.md`.
- Zonas táctiles de al menos 48 dp y respeta `DisplayServer.get_display_safe_area()`.

## No tocar

- `.godot/` (caché del editor), `android/build/` (plantilla de Android), `build/` (exportaciones).
- Keystores y contraseñas: nunca en el repo ni en `export_presets.cfg`. Se pasan por variables de entorno `GODOT_ANDROID_KEYSTORE_RELEASE_*`.
- Si una escena `.tscn` está abierta en el editor de Godot, avisa antes de editarla: el editor puede sobrescribir el cambio.

## Forma de trabajar (skills)

Una herramienta por fase, invocada por nombre. Commit entre pasos.

| Situación | Skill |
| --- | --- |
| Idea o mecánica abierta | `superpowers:brainstorming` |
| Plan antes de tocar código | `superpowers:writing-plans` (**único flujo de plan**) |
| Ejecutar el plan | `superpowers:executing-plans` o `superpowers:subagent-driven-development` si hay muchas tareas independientes |
| Implementar lógica | `superpowers:test-driven-development` (**único TDD**) |
| Bug | `superpowers:systematic-debugging` |
| Antes de decir "hecho" | `superpowers:verification-before-completion` |
| Revisión | `superpowers:requesting-code-review` |

Mapa completo de skills por fase: `mapa-skills-juegos-android.md` del proyecto de asesoría.

## Tests

- Framework: **GUT 9.7** (`addons/gut/`). Configuración en `.gutconfig.json`.
- Tests en `tests/unit/` (lógica de `scripts/core/`) y `tests/scenes/` (escenas instanciadas). Archivos `test_*.gd` que extienden `GutTest`.
- Godot no está en el PATH: los scripts usan la variable `GODOT` o, por defecto, `C:\Users\juanj\Godot\Godot_v4.7.2-stable_win64_console.exe`.

| Qué | Comando (desde la raíz, en Bash) |
| --- | --- |
| Todos los tests en headless | `tools/run-tests.sh` |
| Un solo archivo | `tools/run-tests.sh -gselect=test_smoke.gd` |
| Exportar APK debug (`build/crazy-orcs-debug.apk`) | `tools/export-apk-debug.sh` |

Los dos scripts tienen permiso en `.claude/settings.json` para ejecutarse sin preguntar.

## Pendiente de configurar

1. Preset de exportación Android (`export_presets.cfg`) con el nombre de paquete definitivo, Version Code 1 y Version Name 0.1.0.
2. `target_sdk` 36 en los presets y keystore de release (variables `GODOT_ANDROID_KEYSTORE_RELEASE_*`), antes de publicar.
