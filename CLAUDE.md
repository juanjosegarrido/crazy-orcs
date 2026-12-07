# CLAUDE.md: Crazy Orcs

Plataformas 2D para Android, de desplazamiento continuo y frenético. Descripción completa y lo pendiente en `README.md`. Responde en español.

## Stack

- Godot 4.7 estándar, **GDScript con tipado estático** (`var vida: int = 3`, `func saltar() -> void:`). Nada de C#.
- Renderizador Compatibility. Viewport 1280x720 apaisado, estiramiento `canvas_items` + `expand`.
- Android: Gradle build, **AAB**, `targetSdk` y `compileSdk` **36**. Arquitectura `arm64-v8a`.

## Reglas del juego que el código debe respetar

1. El **salto** es común a todos los niveles y vive en el jugador.
2. Cada **escenario** aporta una **habilidad extra** que el jugador recibe al cargar el nivel. No cablees habilidades en el jugador.
3. No inventes escenarios, habilidades ni niveles: si algo no está en `README.md` o `docs/`, pregunta.

## Dónde va cada cosa

- Escenas pequeñas y compuestas, comunicadas por **señales**. Nada de `get_node("../../X")`.
- Lógica pura (física de salto calculada, reglas, puntuación, guardado) en `scripts/core/` como `RefCounted`, sin nodos.
- Datos (escenarios, niveles, obstáculos) como `Resource` con `class_name` en `scripts/resources/`, guardados en `.tres`.
- Pocos autoloads, en `scripts/autoload/`. Pregunta antes de crear uno nuevo.
- Escenarios y niveles en `scenarios/<nombre>/` (ver `scenarios/README.md`).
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

- Framework: **pendiente** (GUT o GdUnit4, solo uno, versión GDScript). Cuando se elija, se instala en `addons/` y se apunta aquí el comando headless.
- Tests en `tests/unit/` (lógica de `scripts/core/`) y `tests/scenes/` (escenas instanciadas).

## Pendiente de configurar

1. Preset de exportación Android (`export_presets.cfg`) con el nombre de paquete definitivo, Version Code 1 y Version Name 0.1.0.
2. Mapa de entradas (acción `jump` y la de la habilidad extra) y controles táctiles.
3. Framework de tests.
