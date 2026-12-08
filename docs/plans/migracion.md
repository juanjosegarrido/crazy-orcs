# Plan de implementación: migración de Crazy Orcs a Godot

> **Para agentes:** SUB-SKILL OBLIGATORIA: usa `superpowers:subagent-driven-development` (recomendada) o `superpowers:executing-plans` para ejecutar este plan tarea a tarea, y `superpowers:test-driven-development` en cada tarea. Los pasos usan casillas (`- [ ]`) para el seguimiento.

**Objetivo:** el juego de `kotlin-original/` funcionando en Godot con paridad de comportamiento y con las mejoras decididas en `docs/paridad.md`.

**Arquitectura:** hay tres capas.
- **Datos:** `Resource` en `.tres`, a los que se llega por `data/catalogo.tres`.
- **Lógica pura:** `RefCounted` en `scripts/core/`, con `RunSimulation` como módulo profundo de la Partida.
- **Presentación:** escenas que leen el estado y dibujan con `_draw()`.

Tres autoloads (`SaveManager`, `GameState` y `SceneRouter`) unen las capas. La lógica usa la Y hacia arriba de Kotlin y solo `WorldSpace.to_view()` la invierte.

**Tecnología:** Godot 4.7.2 estándar, GDScript con tipado estático, GUT 9.7.1 y renderizador Compatibility.

**Especificación:** `docs/arquitectura.md` (interfaces), `docs/paridad.md` (comportamiento, constantes y textos), `CONTEXT.md` (vocabulario y reglas 1-14) y los ADR 0003 a 0008. Oráculo: `kotlin-original/.../GameEngineTest.kt` y `GameProgressRepositoryTest.kt`. Física validada en el emulador: `prototypes/movimiento/movimiento.gd`.

## Restricciones globales

- GDScript con tipado estático en todo (`var x: float`, `-> void`). Nada de C#.
- Física en `_physics_process` a 60 Hz (`physics_ticks_per_second=60`). Nunca en `_process`. Sin `print()` en bucles.
- Coordenadas de mundo en unidades de Kotlin con la **Y hacia arriba** en `.tres`, `scripts/core/` y tests. Solo `WorldSpace.to_view()` invierte la Y (ADR 0003). Cada archivo de `scripts/core/` empieza con `# Coordenadas de mundo: Y hacia arriba (ADR 0003).`
- Vocabulario de `CONTEXT.md`: **Mundo** (`WorldData`, `mundos/<id>/`), nunca "escenario" ni "bioma".
- Solo tres autoloads, en este orden: `SaveManager`, `GameState`, `SceneRouter`.
- Comunicación por señales; nada de `get_node("../..")`.
- `ui/theme.tres` es la única fuente visual de la UI: ningún `theme_override_*` en escenas.
- Textos de Kotlin copiados literalmente, salvo los cambiados en `docs/paridad.md`.
- **El Avance llega al 100 % al cruzar la Meta**: `advance = clampf(orc.x / (level.finish.x − config.orc_width), 0, 1)`, y vale 1,0 en FINISHED.
- **Preselección**: el siguiente Nivel Disponible sin superar; el 1 si no hay ninguno Superado; el último si están todos Superados.
- Guardado en `user://save.json` con `save_version`; los tests usan `user://tests/` y nunca tocan `user://save.json`.
- Zonas táctiles de 84 u de alto como mínimo (48 dp en un móvil de referencia de 1080 px y 420 dpi) y respeto del área segura.
- Commit por tarea, con la línea `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Sin push salvo que el usuario lo pida.
- Cierra el editor de Godot antes de editar `.tscn`, `.tres` o `project.godot`.

## Puntos de revisión

1. **La app pasa a segundo plano en mitad de la Partida** (una llamada, cambiar de app). Al volver, la Partida debe estar en Pausa, no con el Orco muerto por un `delta` enorme. Test: Tarea 15, `test_app_paused_pauses_run`.
2. **El toque que cierra un Aviso de tutorial no debe hacer saltar al Orco.** Test: Tarea 15, `test_tap_that_dismisses_tutorial_does_not_jump`.
3. **Pantallas más anchas que 16:9 (19,5:9) o más estrechas (4:3).** El Orco sigue al 17 % del ancho y el suelo al 81 % del alto. Test: Tarea 14, `test_center_keeps_framing_on_wide_screens`.
4. **Dos dedos a la vez en la mitad derecha.** Hace un salto por dedo (Salto y Doble salto), como en Kotlin. Test: Tarea 13, `test_two_simultaneous_touches_emit_two_jumps`.
5. **Atrás durante el splash, o dos veces seguidas en el menú.** No cierra a mitad de carga ni pide la salida dos veces. Test: Tarea 23, `test_back_with_empty_stack_does_nothing` y `test_quit_requested_once`.

## Comandos

- Un archivo: `tools/run-tests.sh -gselect=<archivo>.gd`. Si **pasa**, la salida termina en `---- All tests passed! ----`. Si **falla**, muestra el script sin cargar (`Identifier "X" not declared`) o los asserts en rojo.
- Toda la suite: `tools/run-tests.sh`
- APK: `tools/export-apk-debug.sh` y después `adb install -r build/crazy-orcs-debug.apk`
- Captura del emulador: `adb exec-out screencap -p > captura.png`

## Ramas

Una rama por hito, creada desde la del hito anterior: `migracion/H1-datos`, `H2-motor`, `H3-niveles`, `H4-dibujo`, `H5-pantallas`, `H6-theme` y `H7-paridad`.

## Mapa de archivos

| Archivo | Responsabilidad | Tarea |
| --- | --- | --- |
| `scripts/resources/*.gd` | Clases de datos sin reglas | 1 |
| `data/`, `mundos/*/mundo.tres`, `mundos/*/niveles/*.tres` | Contenido | 2, 12, 16 |
| `scripts/core/player_progress.gd` | Reglas de Progreso | 3 |
| `scripts/core/save_codec.gd` | Formato del guardado | 4 |
| `scripts/autoload/save_manager.gd`, `game_state.gd`, `scene_router.gd` | Autoloads | 5, 6, 23 |
| `scripts/core/terrain_profile.gd`, `orc_state.gd`, `hazard_check.gd`, `orc_physics.gd` | Piezas internas de la Partida | 7-9 |
| `scripts/core/run_simulation.gd`, `run_event.gd` | La Partida | 10-12 |
| `scripts/render/world_space.gd`, `scripts/game/camera_rig.gd` | Coordenadas y cámara | 14 |
| `scripts/game/touch_zones.gd`, `game_session.gd`, `level_view.gd`, `orc_view.gd`, `tap_feedback.gd` | Escena de Partida | 13, 15, 19-22, 30 |
| `scripts/render/*_painter.gd`, `palette.gd` | Dibujo portado de `GameRenderer.kt` | 18-21 |
| `scripts/ui/*.gd`, `scenes/ui/**` | Pantallas, HUD y overlays | 24-31 |
| `ui/theme.tres`, `ui/DESIGN.md` | Theme | 32-33 |
| `tests/helpers/level_factory.gd`, `config_factory.gd`, `autopilot.gd`, `stub_screen.tscn` | Ayudantes de test (no son `test_*`, así que GUT no los ejecuta) | 7, 10, 12, 23 |

---

# H1. Datos y guardado

**Se comprueba con:** la suite en verde. El catálogo (2 Mundos, 7 Niveles sin geometría, 4 Modelos y 6 Pieles) se abre en el inspector, y el Progreso sobrevive a cerrar y abrir el juego.

### Tarea 1: clases de datos

**Archivos:**
- Crear: `scripts/resources/game_config.gd`, `skin_data.gd`, `orc_model_data.gd`, `terrain_segment_data.gd`, `obstacle_data.gd`, `pit_data.gd`, `ceiling_data.gd`, `tutorial_trigger_data.gd`, `level_data.gd`, `world_data.gd`, `game_catalog.gd`
- Test: `tests/unit/test_resources.gd`

**Interfaces que produce** (todo `@export` y con tipo):
- `GameConfig`: `orc_width = 44.0`, `orc_height = 52.0`, `run_speed = 390.0`, `gravity = -3400.0`, `jump_velocity = 960.0`, `double_jump_velocity = 880.0`, `max_jumps: int = 2`, `max_lives: int = 5`, `death_duration = 0.72`, `countdown_duration = 1.5`, `finish_width = 36.0`, `finish_height = 150.0`, `max_step_delta = 0.05`.
- `SkinData`: `id: StringName`, `display_name: String`, `base`, `shadow`, `highlight: Color`.
- `OrcModelData`: `id: StringName`, `display_name`, `role_title`, `description: String`, `default_skin: SkinData`, `war_paint`, `eye: Color`.
- `TerrainSegmentData`: `start_x`, `end_x`, `start_y`, `end_y: float`.
- `ObstacleData`: `enum Visual { CUT_LOG, MOSSY_STONE, CAVE_BOULDER, STALAGMITE }`, `id: StringName`, `x`, `y`, `width`, `height: float`, `visual: Visual`.
- `PitData`: `id: StringName`, `x`, `width: float`, `base_y = 0.0`, `depth = 54.0`, `spike_height = 26.0`, `is_long: bool`.
- `CeilingData`: `id: StringName`, `start_x`, `end_x`, `ceiling_y: float`, `stalactite_height = 30.0`.
- `TutorialTriggerData`: `id: StringName`, `trigger_x: float`, `title`, `message: String`.
- `LevelData`: `number: int`, `short_label`, `display_name`, `subtitle: String`, `total_length: float`, `finish: Vector2`, `terrain: Array[TerrainSegmentData]`, `obstacles: Array[ObstacleData]`, `pits: Array[PitData]`, `ceilings: Array[CeilingData]`, `tutorial: Array[TutorialTriggerData]`.
- `WorldData`: `id: StringName`, `display_name`, `subtitle: String`, `levels: Array[LevelData]`, `func level(number: int) -> LevelData` (devuelve `null` si no existe).
- `GameCatalog`: `worlds: Array[WorldData]`, `models: Array[OrcModelData]`, `skins: Array[SkinData]`, `default_model: OrcModelData`, `config: GameConfig`, `func world(id: StringName) -> WorldData`, `func model(id: StringName) -> OrcModelData`, `func skin(id: StringName) -> SkinData` (las tres devuelven `null` si no existe).

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest

func test_game_config_defaults_match_kotlin() -> void:
	var c := GameConfig.new()
	assert_eq([c.orc_width, c.orc_height, c.run_speed, c.gravity], [44.0, 52.0, 390.0, -3400.0])
	assert_eq([c.jump_velocity, c.double_jump_velocity, c.max_jumps, c.max_lives], [960.0, 880.0, 2, 5])
	assert_eq([c.death_duration, c.countdown_duration, c.finish_width, c.finish_height, c.max_step_delta],
		[0.72, 1.5, 36.0, 150.0, 0.05])

func test_pit_and_ceiling_defaults() -> void:
	var p := PitData.new()
	assert_eq([p.base_y, p.depth, p.spike_height, p.is_long], [0.0, 54.0, 26.0, false])
	assert_eq(CeilingData.new().stalactite_height, 30.0)

func test_level_data_starts_empty() -> void:
	var l := LevelData.new()
	assert_eq([l.terrain.size(), l.obstacles.size(), l.pits.size(), l.ceilings.size(), l.tutorial.size()], [0, 0, 0, 0, 0])

func test_lookups() -> void:
	var lvl := LevelData.new(); lvl.number = 2
	var w := WorldData.new(); w.id = &"cuevas"; w.levels = [lvl]
	var cat := GameCatalog.new(); cat.worlds = [w]
	assert_eq(cat.world(&"cuevas"), w)
	assert_eq(w.level(2), lvl)
	assert_null(cat.world(&"nada"))
	assert_null(w.level(9))
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_resources.gd`. Esperado: FAIL (`Identifier "GameConfig" not declared`).
- [ ] **Paso 3:** crear las clases con los campos de arriba (`extends Resource`, `class_name`). Las únicas funciones son las búsquedas, que recorren su array.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_resources.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5: commit**

```bash
git add scripts/resources tests/unit/test_resources.gd
git commit -m "H1: clases Resource de datos"
```

### Tarea 2: contenido del catálogo (metadatos)

**Archivos:**
- Crear: `data/game_config.tres`
- Crear: `data/pieles/{verde_clasico,marron_tierra,cobrizo,ceniza_oscura,acido_toxico,carmesi}.tres`
- Crear: `data/orcos/{grimjaw,kragor,drekthar,vorgath}.tres`
- Crear: `mundos/tierras_toxicas/mundo.tres` y `niveles/nivel_01..04.tres`
- Crear: `mundos/cuevas/mundo.tres` y `niveles/nivel_01..03.tres`
- Crear: `data/catalogo.tres`
- Test: `tests/unit/test_catalog.gd`

**Interfaces:** usa la Tarea 1. Produce `const CATALOG_PATH := "res://data/catalogo.tres"`, que usan las Tareas 6 y 24. Los Niveles solo llevan metadatos, `total_length` y `finish`. La geometría llega en las Tareas 12 (Tierras Tóxicas 1) y 16 (el resto).

- [ ] **Paso 1: test que falla.** Los textos se copian literalmente de `BiomeId` y `LevelId` en `GameModels.kt`.

```gdscript
extends GutTest
var cat: GameCatalog

func before_all() -> void:
	cat = load("res://data/catalogo.tres")

func test_worlds_in_order() -> void:
	assert_eq(cat.worlds.map(func(w: WorldData) -> StringName: return w.id), [&"tierras_toxicas", &"cuevas"])
	assert_eq(cat.worlds[0].display_name, "Tierras Tóxicas")
	assert_eq(cat.worlds[0].subtitle, "4 niveles • Ruinas ácidas, troncos, piedras y fosos")
	assert_eq(cat.worlds[1].subtitle, "3 niveles • Estalagmitas, terreno multinivel y techos letales")

func test_levels_metadata() -> void:
	# [mundo, número, short_label, total_length, finish]
	var rows: Array = [
		[0, 1, "Nivel 1 • Tutorial", 6800.0, Vector2(6400, 52)],
		[0, 2, "Nivel 2 • Estándar", 7920.0, Vector2(7700, 0)],
		[0, 3, "Nivel 3 • Extremo", 8400.0, Vector2(8180, 0)],
		[0, 4, "Nivel 4 • Colosos", 9000.0, Vector2(8780, 0)],
		[1, 1, "Nivel 1 • Galerías", 7920.0, Vector2(7700, 0)],
		[1, 2, "Nivel 2 • Abismo", 8600.0, Vector2(8380, 0)],
		[1, 3, "Nivel 3 • Sima Profunda", 8200.0, Vector2(7980, 0)],
	]
	for r: Array in rows:
		var lvl: LevelData = cat.worlds[r[0]].level(r[1])
		assert_eq([lvl.short_label, lvl.total_length, lvl.finish], [r[2], r[3], r[4]])
	assert_eq(cat.worlds[0].level(1).display_name, "Tierras Tóxicas • Nivel 1")
	assert_eq(cat.worlds[0].level(4).subtitle, "Obstáculos gigantes (+50% altura) que exigen doble salto")

func test_skins() -> void:
	var expected := {
		&"verde_clasico": ["Verde Clásico", "4B6B32", "283B19", "6B8F47"],
		&"marron_tierra": ["Marrón Tierra", "6E4B33", "3E2718", "8C6347"],
		&"cobrizo": ["Cobrizo", "8F492C", "522514", "B0613E"],
		&"ceniza_oscura": ["Ceniza Oscura", "535E4B", "2D3428", "707D66"],
		&"acido_toxico": ["Ácido Tóxico", "5E8A2B", "324D14", "86B848"],
		&"carmesi": ["Carmesí", "7C3232", "4A1A1A", "A34B4B"],
	}
	assert_eq(cat.skins.size(), 6)
	for id: StringName in expected:
		var s: SkinData = cat.skin(id)
		var e: Array = expected[id]
		assert_eq([s.display_name, s.base, s.shadow, s.highlight], [e[0], Color(e[1]), Color(e[2]), Color(e[3])])

func test_models() -> void:
	var expected := {
		&"grimjaw": ["Grimjaw", "Señor de Guerra", &"verde_clasico", "8C1D18", "FFB300"],
		&"kragor": ["Kragor", "Corsario Tuerto", &"ceniza_oscura", "2B221D", "FF5252"],
		&"drekthar": ["Drek'thar", "Chamán Salvaje", &"marron_tierra", "5E35B1", "4DD0E1"],
		&"vorgath": ["Vorgath", "Coloso de Hierro", &"cobrizo", "37474F", "FF6E40"],
	}
	for id: StringName in expected:
		var m: OrcModelData = cat.model(id)
		var e: Array = expected[id]
		assert_eq([m.display_name, m.role_title, m.default_skin.id, m.war_paint, m.eye],
			[e[0], e[1], e[2], Color(e[3]), Color(e[4])])
	assert_eq(cat.default_model.id, &"grimjaw")
	assert_eq(cat.models[0].description, "Hombrera de acero con pinchos y cicatriz de batalla")
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_catalog.gd`. Esperado: FAIL (no se puede cargar `catalogo.tres`).
- [ ] **Paso 3:** escribir los `.tres`. Textos, descripciones y subtítulos se copian literalmente de `GameModels.kt` (`OrcModel`, `OrcSkinColor`, `BiomeId` y `LevelId`). `catalogo.tres` referencia los 2 Mundos, los 4 Modelos (en el orden de Kotlin), las 6 Pieles, `default_model = grimjaw` y `game_config.tres`.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_catalog.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H1: catálogo con 2 Mundos, 7 Niveles, 4 Modelos y 6 Pieles` (con `git add data mundos tests/unit/test_catalog.gd`).

### Tarea 3: reglas del Progreso (`PlayerProgress`)

**Archivos:**
- Crear: `scripts/core/player_progress.gd`
- Test: `tests/unit/test_player_progress.gd`

**Interfaces que produce:**
- `class_name PlayerProgress extends RefCounted`
- `enum LevelState { LOCKED, AVAILABLE, COMPLETED }`
- `var catalog: GameCatalog` (lectura)
- `func _init(cat: GameCatalog) -> void`
- `func level_state(world_id: StringName, number: int) -> LevelState`
- `func highest_completed(world_id: StringName) -> int`
- `func preselected_level(world_id: StringName) -> int`
- `func mark_completed(world_id: StringName, number: int) -> bool`: devuelve `true` si el Progreso ha cambiado; limita el número a `[0, número de Niveles]`.
- `func select_model(model_id: StringName) -> void`
- `func set_active_skin(skin_id: StringName) -> void`
- `func active_model() -> OrcModelData`
- `func skin_for(model_id: StringName) -> SkinData`

- [ ] **Paso 1: test que falla.** Los tres de `GameProgressRepositoryTest` portados, con la Preselección nueva, más los casos nuevos.

```gdscript
extends GutTest
const TT := &"tierras_toxicas"
const CV := &"cuevas"
var p: PlayerProgress

func before_each() -> void:
	p = PlayerProgress.new(load("res://data/catalogo.tres"))

func test_initial_unlocks_only_level_1_and_preselects_it() -> void:
	assert_eq([p.level_state(TT, 1), p.level_state(TT, 2), p.level_state(TT, 4)],
		[PlayerProgress.LevelState.AVAILABLE, PlayerProgress.LevelState.LOCKED, PlayerProgress.LevelState.LOCKED])
	assert_eq([p.level_state(CV, 1), p.level_state(CV, 2)],
		[PlayerProgress.LevelState.AVAILABLE, PlayerProgress.LevelState.LOCKED])
	assert_eq([p.preselected_level(TT), p.preselected_level(CV)], [1, 1])

func test_completing_unlocks_sequentially_and_preselects_next() -> void:
	assert_true(p.mark_completed(TT, 1))
	assert_eq(p.level_state(TT, 2), PlayerProgress.LevelState.AVAILABLE)
	assert_eq(p.level_state(TT, 3), PlayerProgress.LevelState.LOCKED)
	assert_eq(p.preselected_level(TT), 2)  # Kotlin decía 1: decisión de la paridad
	assert_eq(p.level_state(CV, 2), PlayerProgress.LevelState.LOCKED)
	p.mark_completed(TT, 2)
	assert_eq(p.preselected_level(TT), 3)
	p.mark_completed(CV, 2)
	assert_eq(p.level_state(CV, 3), PlayerProgress.LevelState.AVAILABLE)

func test_preselects_last_when_world_complete() -> void:
	for n in range(1, 5):
		p.mark_completed(TT, n)
	assert_eq(p.preselected_level(TT), 4)

func test_mark_completed_again_changes_nothing() -> void:
	p.mark_completed(TT, 3)
	assert_false(p.mark_completed(TT, 1))
	assert_eq(p.highest_completed(TT), 3)

func test_mark_completed_clamps() -> void:
	p.mark_completed(CV, 99)
	assert_eq(p.highest_completed(CV), 3)

func test_skins_are_per_model_and_follow_active() -> void:
	p.select_model(&"kragor"); p.set_active_skin(&"carmesi")
	p.select_model(&"grimjaw"); p.set_active_skin(&"cobrizo")
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"cobrizo"])
	p.select_model(&"kragor")
	assert_eq(p.skin_for(&"kragor").id, &"carmesi")
	assert_eq(p.skin_for(&"vorgath").id, &"cobrizo")  # su Piel por defecto
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_player_progress.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. Estado interno: `_active: StringName`, `_skins: Dictionary` (modelo → piel) y `_highest: Dictionary` (mundo → int). `preselected_level = clampi(highest + 1, 1, número de Niveles)`. Ids desconocidos: `select_model` y `set_active_skin` no hacen nada.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_player_progress.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H1: reglas de Progreso, desbloqueo y Preselección`.

### Tarea 4: formato del guardado (`SaveCodec`)

**Archivos:**
- Crear: `scripts/core/save_codec.gd`
- Crear: `tests/fixtures/saves/v1.json` (y borrar el `.gitkeep`)
- Test: `tests/unit/test_save_codec.gd`

**Interfaces:**
- Usa: `PlayerProgress` (Tarea 3).
- Produce: `class_name SaveCodec`, `const SAVE_VERSION := 1`, `static func encode(p: PlayerProgress) -> Dictionary`, `static func decode(data: Variant, cat: GameCatalog) -> PlayerProgress`.

Contenido de `v1.json`:

```json
{"save_version": 1, "active_model": "kragor",
 "skins": {"grimjaw": "verde_clasico", "kragor": "carmesi", "drekthar": "marron_tierra", "vorgath": "cobrizo"},
 "highest_completed": {"tierras_toxicas": 2, "cuevas": 0}}
```

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
var cat: GameCatalog

func before_all() -> void:
	cat = load("res://data/catalogo.tres")

func test_round_trip() -> void:
	var p := PlayerProgress.new(cat)
	p.select_model(&"kragor"); p.set_active_skin(&"carmesi"); p.mark_completed(&"cuevas", 2)
	var q := SaveCodec.decode(SaveCodec.encode(p), cat)
	assert_eq([q.active_model().id, q.skin_for(&"kragor").id, q.highest_completed(&"cuevas")], [&"kragor", &"carmesi", 2])

func test_encode_has_version_1() -> void:
	assert_eq(SaveCodec.encode(PlayerProgress.new(cat))["save_version"], 1)

func test_decode_fixture_v1() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/saves/v1.json"))
	var p := SaveCodec.decode(data, cat)
	assert_eq([p.active_model().id, p.skin_for(&"kragor").id, p.highest_completed(&"tierras_toxicas")], [&"kragor", &"carmesi", 2])

func test_decode_tolerates_invalid_values() -> void:
	var p := SaveCodec.decode({"save_version": 1, "active_model": "nadie", "skins": {"grimjaw": "morado"},
		"highest_completed": {"tierras_toxicas": 99, "cuevas": -3}}, cat)
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"verde_clasico"])
	assert_eq([p.highest_completed(&"tierras_toxicas"), p.highest_completed(&"cuevas")], [4, 0])

func test_decode_empty_garbage_or_newer_gives_empty_progress() -> void:
	for data: Variant in [{}, "basura", null, {"save_version": 2, "active_model": "kragor"}]:
		var p := SaveCodec.decode(data, cat)
		assert_eq([p.active_model().id, p.highest_completed(&"tierras_toxicas")], [&"grimjaw", 0])
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_save_codec.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. `decode` crea un `PlayerProgress` vacío y aplica los datos con sus métodos públicos (`select_model` y `set_active_skin` por cada Modelo, `mark_completed` por cada Mundo, y al final `select_model(active)`). Si la versión no es exactamente 1, o los datos no son un diccionario, devuelve el Progreso vacío. Las migraciones futuras se encadenan con `match version` antes de aplicar.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_save_codec.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H1: SaveCodec con save_version 1 y fixture`.

### Tarea 5: autoload `SaveManager`

**Archivos:**
- Crear: `scripts/autoload/save_manager.gd`
- Modificar: `project.godot` (`[autoload]`, `SaveManager="*res://scripts/autoload/save_manager.gd"`, el primero)
- Test: `tests/unit/test_save_manager.gd`

**Interfaces que produce:** `extends Node` sin `class_name`, `var save_path: String = "user://save.json"`, `func load_data() -> Variant` (devuelve `{}` si el archivo no existe o está corrupto) y `func save_data(data: Dictionary) -> void` (escribe `save_path + ".tmp"` y lo renombra con `DirAccess.rename_absolute`).

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
const PATH := "user://tests/save.json"
var sm: Node

func before_each() -> void:
	DirAccess.make_dir_recursive_absolute("user://tests")
	sm = add_child_autofree(preload("res://scripts/autoload/save_manager.gd").new())
	sm.save_path = PATH

func after_each() -> void:
	for f in [PATH, PATH + ".tmp"]:
		if FileAccess.file_exists(f): DirAccess.remove_absolute(f)

func test_missing_returns_empty() -> void:
	assert_eq(sm.load_data(), {})

func test_save_then_load() -> void:
	sm.save_data({"save_version": 1, "active_model": "kragor"})
	assert_eq(sm.load_data(), {"save_version": 1, "active_model": "kragor"})

func test_corrupt_returns_empty() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE); f.store_string("{no es json"); f.close()
	assert_eq(sm.load_data(), {})

func test_no_tmp_left_behind() -> void:
	sm.save_data({"a": 1})
	assert_false(FileAccess.file_exists(PATH + ".tmp"))
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_save_manager.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar y registrar el autoload.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_save_manager.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H1: autoload SaveManager`.

### Tarea 6: autoload `GameState`

**Archivos:**
- Crear: `scripts/autoload/game_state.gd`
- Modificar: `project.godot` (`GameState`, después de `SaveManager`)
- Test: `tests/unit/test_game_state.gd`

**Interfaces:**
- Usa: `SaveManager`, `SaveCodec`, `PlayerProgress` y `CATALOG_PATH`.
- Produce:
  - `var catalog: GameCatalog` y `var progress: PlayerProgress`
  - `signal progress_changed`
  - `func reload() -> void`: vuelve a leer `SaveManager.load_data()`.
  - `func select_model(id: StringName) -> void` y `func set_active_skin(id: StringName) -> void`
  - `func complete_level(world_id: StringName, number: int) -> void`

  Todas guardan y emiten la señal, salvo `complete_level` cuando `mark_completed` devuelve `false`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
const PATH := "user://tests/state.json"
var original_path: String

func before_each() -> void:
	DirAccess.make_dir_recursive_absolute("user://tests")
	original_path = SaveManager.save_path
	SaveManager.save_path = PATH
	if FileAccess.file_exists(PATH): DirAccess.remove_absolute(PATH)
	GameState.reload()
	watch_signals(GameState)

func after_each() -> void:
	SaveManager.save_path = original_path
	GameState.reload()

func test_loads_catalog() -> void:
	assert_eq(GameState.catalog.worlds.size(), 2)

func test_select_model_saves_and_emits() -> void:
	GameState.select_model(&"vorgath")
	assert_signal_emitted(GameState, "progress_changed")
	assert_eq(SaveManager.load_data()["active_model"], "vorgath")

func test_complete_level_persists_across_reload() -> void:
	GameState.complete_level(&"cuevas", 1)
	GameState.reload()
	assert_eq(GameState.progress.highest_completed(&"cuevas"), 1)

func test_complete_level_twice_emits_once() -> void:
	GameState.complete_level(&"cuevas", 1)
	GameState.complete_level(&"cuevas", 1)
	assert_signal_emit_count(GameState, "progress_changed", 1)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_game_state.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. `_ready()` carga el catálogo y llama a `reload()`.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` en toda la suite.
- [ ] **Paso 5:** commit `H1: autoload GameState con guardado tras cada cambio`.

---

# H2. Motor de juego y Partida jugable

**Se comprueba con:** la suite en verde y Tierras Tóxicas 1, dibujado con rectángulos, jugable en el emulador. Hay que poder ver Start, saltos, Avisos, Muerte con Cuenta atrás, Meta y el Nivel guardado como Superado.

### Tarea 7: `TerrainProfile` y ayudante `LevelFactory`

**Archivos:**
- Crear: `scripts/core/terrain_profile.gd`, `tests/helpers/level_factory.gd`, `tests/helpers/config_factory.gd`
- Test: `tests/unit/test_terrain_profile.gd`

**Interfaces que produce:**
- `class_name TerrainProfile extends RefCounted`
  - `func _init(segments: Array[TerrainSegmentData]) -> void`
  - `func ground_height_at(x: float) -> float`: devuelve 0 si no hay Tramos. Antes del primer Tramo usa su altura inicial y después del último, su altura final.
  - `static func is_slope(s: TerrainSegmentData) -> bool`: `absf(end_y − start_y) > 0.5`.
  - `func step_wall_hit(prev_y: float, next_x: float, next_y: float, orc_width: float) -> bool`
- `class_name LevelFactory` (ayudante de test):
  - `static func level(total_length: float, finish_x: float, finish_y := 0.0) -> LevelData`
  - `static func seg(sx: float, ex: float, sy: float, ey: float) -> TerrainSegmentData`
  - `static func obstacle(x: float, w: float, h: float, y := 0.0, visual := ObstacleData.Visual.CUT_LOG) -> ObstacleData`
  - `static func pit(x: float, w: float, is_long := false, base_y := 0.0) -> PitData`
  - `static func ceiling(sx: float, ex: float, cy: float, h := 30.0) -> CeilingData`
- `class_name ConfigFactory`: `static func config(overrides := {}) -> GameConfig`, que aplica cada clave con `set()`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
var t: TerrainProfile

func before_each() -> void:
	t = TerrainProfile.new([LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80),
		LevelFactory.seg(700, 1500, 80, 80), LevelFactory.seg(1500, 2200, 130, 130), LevelFactory.seg(2200, 3000, 138, 138)])

func test_ground_flat_and_slope() -> void:
	assert_almost_eq(t.ground_height_at(100), 0.0, 0.001)
	assert_almost_eq(t.ground_height_at(500), 40.0, 0.001)

func test_ground_outside_segments() -> void:
	assert_eq([t.ground_height_at(-50), t.ground_height_at(9999), TerrainProfile.new([]).ground_height_at(5)], [0.0, 138.0, 0.0])

func test_is_slope_threshold() -> void:
	assert_eq([TerrainProfile.is_slope(LevelFactory.seg(0, 1, 0, 0.5)), TerrainProfile.is_slope(LevelFactory.seg(0, 1, 0, 0.6))], [false, true])

func test_step_wall_above_10_hits() -> void:
	assert_true(t.step_wall_hit(80.0, 1500.0 - 44.0 + 7.0, 80.0, 44.0))   # escalón de +50 en x = 1500

func test_step_of_10_or_less_does_not_hit() -> void:
	assert_false(t.step_wall_hit(130.0, 2200.0 - 44.0 + 7.0, 130.0, 44.0))  # +8

func test_no_hit_if_above_step_top_minus_9() -> void:
	assert_false(t.step_wall_hit(122.0, 1500.0 - 44.0 + 7.0, 125.0, 44.0))
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_terrain_profile.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. `step_wall_hit` porta `detectAbruptStepWallCollision` de `GameEngine.kt`: frente en `next_x + w − 6`, espalda en `next_x + 6`, zona de 14 u desde el escalón y `min(prev_y, next_y) < right.start_y − 9`. Escribir también los dos ayudantes.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_terrain_profile.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: perfil de Terreno y ayudantes de test`.

### Tarea 8: `OrcState` y `HazardCheck`

**Archivos:**
- Crear: `scripts/core/orc_state.gd`, `scripts/core/hazard_check.gd`
- Test: `tests/unit/test_hazard_check.gd`

**Interfaces que produce:**
- `class_name OrcState extends RefCounted`: `x`, `y`, `vx`, `vy`, `anim_time: float`, `width := 44.0`, `height := 52.0`, `grounded := true`, `jumps_used := 0`, `jumped_from_ground := false`.
- `class_name HazardCheck`:
  - `enum Kind { NONE, OBSTACLE, STEP_WALL, PIT, CEILING }`
  - `static func is_over_pit(center_x: float, pits: Array[PitData]) -> bool`
  - `static func check(orc: OrcState, level: LevelData) -> Kind`: comprueba en orden CEILING, OBSTACLE y PIT. La pared de Escalón la detecta `OrcPhysics`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest

func _orc(x: float, y: float) -> OrcState:
	var o := OrcState.new(); o.x = x; o.y = y; return o

func test_obstacle_overlap_uses_insets() -> void:
	var l := LevelFactory.level(2000, 2000); l.obstacles = [LevelFactory.obstacle(100, 50, 68)]
	assert_eq(HazardCheck.check(_orc(100 - 44 + 9.1, 0), l), HazardCheck.Kind.OBSTACLE)  # 6 + 3 de margen
	assert_eq(HazardCheck.check(_orc(100 - 44 + 8.9, 0), l), HazardCheck.Kind.NONE)

func test_obstacle_top_also_kills() -> void:
	var l := LevelFactory.level(2000, 2000); l.obstacles = [LevelFactory.obstacle(100, 50, 68)]
	assert_eq(HazardCheck.check(_orc(110, 55), l), HazardCheck.Kind.OBSTACLE)  # encima: el pie a 61 < 65

func test_over_pit_uses_center_with_4_margin() -> void:
	var pits: Array[PitData] = [LevelFactory.pit(100, 122)]
	assert_eq([HazardCheck.is_over_pit(104.1, pits), HazardCheck.is_over_pit(103.9, pits), HazardCheck.is_over_pit(217.9, pits)], [true, false, true])

func test_spikes_kill_at_minus_28() -> void:
	var l := LevelFactory.level(2000, 2000); l.pits = [LevelFactory.pit(100, 122)]
	assert_eq([HazardCheck.check(_orc(130, -28.0), l), HazardCheck.check(_orc(130, -27.0), l)], [HazardCheck.Kind.PIT, HazardCheck.Kind.NONE])

func test_ceiling_kills_when_head_reaches_tip() -> void:
	var l := LevelFactory.level(2000, 2000); l.ceilings = [LevelFactory.ceiling(0, 500, 230, 32)]
	assert_eq([HazardCheck.check(_orc(100, 146.0), l), HazardCheck.check(_orc(100, 145.0), l)], [HazardCheck.Kind.CEILING, HazardCheck.Kind.NONE])
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_hazard_check.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar portando `collidesWith`, `isOrcOverPit`, `collidesWithSpikes` y `CeilingZone.collidesWith` de `GameModels.kt`.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_hazard_check.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: estado del Orco y detección de Peligros`.

### Tarea 9: `OrcPhysics`

**Archivos:**
- Crear: `scripts/core/orc_physics.gd`
- Test: `tests/unit/test_orc_physics.gd`

**Interfaces:**
- Usa: `OrcState`, `TerrainProfile`, `HazardCheck.is_over_pit` y `GameConfig`.
- Produce: `class_name OrcPhysics`, `enum Jump { NONE, JUMP, DOUBLE }`, `static func try_jump(orc: OrcState, cfg: GameConfig) -> Jump` y `static func integrate(orc: OrcState, dt: float, cfg: GameConfig, terrain: TerrainProfile, pits: Array[PitData]) -> bool`. `integrate` devuelve `true` si el Orco ha chocado con la pared de un Escalón.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
var cfg := GameConfig.new()
var flat := TerrainProfile.new([])

func _running() -> OrcState:
	var o := OrcState.new(); o.vx = 390.0; return o

func test_ground_jump_then_double_then_none() -> void:
	var o := _running()
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.JUMP); assert_eq(o.vy, 960.0)
	OrcPhysics.integrate(o, 1.0 / 60.0, cfg, flat, [])
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.DOUBLE); assert_eq(o.vy, 880.0)
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.NONE)

func test_landing_resets_jumps() -> void:
	var o := _running(); OrcPhysics.try_jump(o, cfg)
	for i in 120: OrcPhysics.integrate(o, 1.0 / 60.0, cfg, flat, [])
	assert_eq([o.grounded, o.jumps_used, o.jumped_from_ground, o.y], [true, 0, false, 0.0])

func test_follows_slopes_without_jumping() -> void:
	var t := TerrainProfile.new([LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80), LevelFactory.seg(700, 1100, 80, 30)])
	var o := _running(); var max_y := 0.0
	while o.x < 1050.0:
		OrcPhysics.integrate(o, 1.0 / 60.0, cfg, t, [])
		max_y = maxf(max_y, o.y)
	assert_gte(max_y, 75.0); assert_true(o.grounded)

func test_no_air_jump_after_walking_off_edge() -> void:
	var t := TerrainProfile.new([LevelFactory.seg(0, 100, 120, 120), LevelFactory.seg(100, 2000, 0, 0)])
	var o := _running(); o.y = 120.0
	while o.grounded: OrcPhysics.integrate(o, 1.0 / 60.0, cfg, t, [])
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.NONE)  # regla nueva de la paridad
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_orc_physics.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
  - `integrate` es el algoritmo de `_step_playing` en `prototypes/movimiento/movimiento.gd` (movimiento, `over_pit`, Cuestas con `max(vx·dt·0,75, 10)`, aterrizaje con tolerancia de 9 u y pie delantero a −10 u), sin los Peligros. Al aterrizar repone `jumps_used = 0` y `jumped_from_ground = false`. También suma `dt` a `anim_time`.
  - `try_jump`: en el suelo da 960 y marca `jumped_from_ground`; en el aire, solo si `jumped_from_ground` y `jumps_used < max_jumps`, da 880.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_orc_physics.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: física del Orco con la regla del primer salto`.

### Tarea 10: `RunSimulation`: fases, Muerte, Vidas y Cuenta atrás

**Archivos:**
- Crear: `scripts/core/run_simulation.gd`, `scripts/core/run_event.gd`
- Test: `tests/unit/test_run_simulation.gd`

**Interfaces:**
- Usa: las Tareas 7 a 9.
- Produce:
  - `class_name RunEvent extends RefCounted`: `enum Kind { DIED, RESPAWNED, COUNTDOWN_FINISHED, TUTORIAL_SHOWN, FINISHED, GAME_OVER }`, `var kind: Kind`, `var data: Variant`, `static func make(k: Kind, d: Variant = null) -> RunEvent`.
  - `class_name RunSimulation extends RefCounted`:
    - `enum Phase { READY, COUNTDOWN, PLAYING, PAUSED, TUTORIAL_PAUSED, DYING, GAME_OVER, FINISHED }`
    - `func _init(level: LevelData, cfg: GameConfig) -> void`
    - `var level: LevelData`, `var config: GameConfig`, `var phase: Phase`, `var orc: OrcState`, `var lives: int`, `var countdown_left: float`, `var death_progress: float`, `var death_cause: HazardCheck.Kind`, `var active_tutorial: TutorialTriggerData`, `var advance: float` (getter)
    - `func start() -> void`, `func jump() -> void`
    - `func step(delta: float) -> Array[RunEvent]`
    - `func ground_at(x: float) -> float`, para la cámara.

  Las Tareas 11 y 12 añaden `pause`, `resume` y `dismiss_tutorial`.

- [ ] **Paso 1: test que falla.** Los tests de `GameEngineTest.kt` portados (mismos niveles, pasos y asserts) más los nuevos.

```gdscript
extends GutTest
const DT := 1.0 / 60.0
const P := RunSimulation.Phase

func _run(sim: RunSimulation, n: int, dt := DT, on_step := Callable()) -> void:
	for i in n:
		if sim.phase != P.PLAYING: return
		if on_step.is_valid(): on_step.call(sim)
		sim.step(dt)

func _slope_level() -> LevelData:
	var l := LevelFactory.level(2500, 2400, 80)
	l.terrain = [LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80), LevelFactory.seg(700, 1100, 80, 30),
		LevelFactory.seg(1100, 1500, 30, 30), LevelFactory.seg(1500, 2200, 80, 80)]
	return l

func test_slopes_auto_and_crash_into_unjumped_step() -> void:  # multilevelTerrain_… (1)
	var sim := RunSimulation.new(_slope_level(), GameConfig.new()); sim.start()
	var seen := {"max_y": 0.0, "descended": false}
	_run(sim, 300, DT, func(s: RunSimulation) -> void:
		seen.max_y = maxf(seen.max_y, s.orc.y)
		if s.orc.x >= 950 and s.orc.x <= 1250 and s.orc.y < 60: seen.descended = true)
	assert_gte(seen.max_y, 75.0); assert_true(seen.descended)
	assert_eq([sim.phase, sim.death_cause], [P.DYING, HazardCheck.Kind.STEP_WALL])

func test_jump_before_step_reaches_finish() -> void:  # multilevelTerrain_… (2)
	var sim := RunSimulation.new(_slope_level(), GameConfig.new()); sim.start()
	var jumped := [false]
	_run(sim, 500, DT, func(s: RunSimulation) -> void:
		if not jumped[0] and s.orc.x + 44 >= 1455: s.jump(); jumped[0] = true)
	assert_eq([sim.phase, sim.lives], [P.FINISHED, 5])

func test_giant_obstacle_single_jump_dies_double_passes() -> void:  # toxicLevel4GiantObstacles_…
	var l := LevelFactory.level(2400, 2200); l.obstacles = [LevelFactory.obstacle(520, 62, 156)]
	var single := RunSimulation.new(l, GameConfig.new()); single.start()
	var done := [false]
	_run(single, 180, DT, func(s: RunSimulation) -> void:
		if not done[0] and s.orc.x >= 420: s.jump(); done[0] = true)
	assert_eq(single.phase, P.DYING)
	var double := RunSimulation.new(l, GameConfig.new()); double.start()
	var j := [false, false]
	_run(double, 450, DT, func(s: RunSimulation) -> void:
		if not j[0] and s.orc.x + 44 >= 410: s.jump(); j[0] = true
		elif j[0] and not j[1] and s.orc.vy <= 450: s.jump(); j[1] = true)
	assert_eq([double.phase, double.lives], [P.FINISHED, 5])

func test_drop_under_low_ceiling_survives_but_jump_dies() -> void:  # caveLevel3DropOff_…
	var l := LevelFactory.level(2000, 1800)
	l.terrain = [LevelFactory.seg(0, 700, 120, 120), LevelFactory.seg(700, 2200, 0, 0)]
	l.ceilings = [LevelFactory.ceiling(480, 950, 236, 32)]
	var drop := RunSimulation.new(l, GameConfig.new()); drop.start()
	_run(drop, 350)
	assert_eq([drop.phase, drop.lives], [P.FINISHED, 5])
	var jumper := RunSimulation.new(l, GameConfig.new()); jumper.start()
	var done := [false]
	_run(jumper, 200, DT, func(s: RunSimulation) -> void:
		if not done[0] and s.orc.x >= 560: s.jump(); done[0] = true)
	assert_eq([jumper.phase, jumper.lives, jumper.death_cause], [P.DYING, 4, HazardCheck.Kind.CEILING])

func test_falling_into_pit_dies() -> void:  # fallingIntoSpikePit_…
	var l := LevelFactory.level(7920, 7920); l.pits = [LevelFactory.pit(30, 92)]
	var sim := RunSimulation.new(l, ConfigFactory.config({"death_duration": 0.5})); sim.start()
	_run(sim, 20, 0.025)
	assert_eq([sim.phase, sim.lives, sim.death_cause], [P.DYING, 4, HazardCheck.Kind.PIT])
	assert_lt(sim.orc.y, 0.0)

func test_low_ceiling_single_ok_double_dies() -> void:  # caveOppressiveLowCeiling_…
	var l := LevelFactory.level(7920, 7920); l.ceilings = [LevelFactory.ceiling(0, 2500, 230, 32)]
	var cfg := ConfigFactory.config({"death_duration": 0.4})
	var single := RunSimulation.new(l, cfg); single.start(); single.jump()
	for i in 30: single.step(0.025)
	assert_eq([single.phase, single.lives], [P.PLAYING, 5])
	var double := RunSimulation.new(l, cfg); double.start(); double.jump()
	for i in 6: double.step(0.03)
	double.jump()
	_run(double, 15, 0.03)
	assert_eq([double.phase, double.lives], [P.DYING, 4])

func test_losing_last_life_game_over_and_new_run_is_clean() -> void:  # losingLastLife_…
	var l := LevelFactory.level(7920, 7920); l.obstacles = [LevelFactory.obstacle(50, 44, 50)]
	var cfg := ConfigFactory.config({"max_lives": 1, "death_duration": 0.25, "run_speed": 400.0})
	var sim := RunSimulation.new(l, cfg); sim.start()
	for i in 30: sim.step(0.04)
	assert_eq([sim.phase, sim.lives], [P.GAME_OVER, 0])
	var fresh := RunSimulation.new(l, cfg)
	assert_eq([fresh.phase, fresh.lives, fresh.orc.x, fresh.orc.y, fresh.orc.vx, fresh.orc.vy], [P.READY, 1, 0.0, 0.0, 0.0, 0.0])
	assert_null(fresh.active_tutorial)

func test_death_knockback() -> void:
	var l := LevelFactory.level(7920, 7920); l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new()); sim.start()
	_run(sim, 120)
	assert_eq([sim.orc.vx, sim.orc.vy], [0.0, 480.0])  # el fotograma de la Muerte; con Techo sería -160

func test_respawn_goes_to_countdown_then_playing() -> void:
	var l := LevelFactory.level(7920, 7920); l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new()); sim.start()
	var events: Array[RunEvent] = []
	for i in 400:
		events.append_array(sim.step(DT))
		if sim.phase == P.COUNTDOWN: break
	assert_eq([sim.phase, sim.lives, sim.orc.x], [P.COUNTDOWN, 4, 0.0])
	assert_almost_eq(sim.countdown_left, 1.5, 0.02)
	for i in 89: sim.step(DT)
	assert_eq(sim.phase, P.COUNTDOWN)
	for i in 2: events.append_array(sim.step(DT))
	assert_eq([sim.phase, sim.orc.vx], [P.PLAYING, 390.0])
	var kinds := events.map(func(e: RunEvent) -> RunEvent.Kind: return e.kind)
	assert_has(kinds, RunEvent.Kind.DIED); assert_has(kinds, RunEvent.Kind.RESPAWNED); assert_has(kinds, RunEvent.Kind.COUNTDOWN_FINISHED)

func test_jump_ignored_outside_playing() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.jump()
	assert_eq([sim.phase, sim.orc.vy], [P.READY, 0.0])

func test_step_clamps_delta() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new()); sim.start()
	sim.step(1.0)
	assert_almost_eq(sim.orc.x, 19.5, 0.001)  # 390 · 0,05
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_run_simulation.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar `step`. Hace `dt = minf(delta, cfg.max_step_delta)` y despacha por fase:
  - **PLAYING:** primero `OrcPhysics.integrate` (si devuelve `true`, la causa es STEP_WALL) y después `HazardCheck.check`. La causa es CEILING si la hay; si no, STEP_WALL; si no, la que dé `check`. Con causa: `lives -= 1`, `vx = 0`, `vy = -160` si es CEILING o `480` en otro caso, fase DYING y evento `DIED(causa)`.
  - **DYING:** cuerpo de `updateDying` de Kotlin, sin bajar de `ground − 0,8 · alto`. Al llegar a `death_duration`: con Vidas, el Orco vuelve a la salida en COUNTDOWN con `countdown_left = countdown_duration` y evento RESPAWNED; sin Vidas, GAME_OVER y su evento.
  - **COUNTDOWN:** resta `dt`; al llegar a ≤ 0, PLAYING con `vx = run_speed` y evento COUNTDOWN_FINISHED.
  - **Salida:** `x = 0` e `y = ground_at(orc_width / 2)`. El `OrcState` se crea con `width = cfg.orc_width` y `height = cfg.orc_height`, porque los tests cambian el ancho.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_run_simulation.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: RunSimulation con Muerte, Vidas y Cuenta atrás`.

### Tarea 11: `RunSimulation`: Meta, Avance y Pausa

**Archivos:**
- Modificar: `scripts/core/run_simulation.gd`
- Test: `tests/unit/test_run_simulation_finish_pause.gd`

**Interfaces que produce:** `func pause() -> void` (desde PLAYING, COUNTDOWN o TUTORIAL_PAUSED) y `func resume() -> void` (vuelve a la fase anterior). Con FINISHED se emite el evento `FINISHED`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
const P := RunSimulation.Phase

func test_reaching_finish_stops_and_marks_finished() -> void:  # reachingFinishLine_…
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), ConfigFactory.config({"orc_width": 40.0, "run_speed": 500.0}))
	sim.start()
	var finished := false
	for i in 200:
		for e: RunEvent in sim.step(0.04): finished = finished or e.kind == RunEvent.Kind.FINISHED
	assert_eq([sim.phase, sim.orc.vx, sim.orc.x, finished], [P.FINISHED, 0.0, 1960.0, true])

func test_advance_reaches_100() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 1044), GameConfig.new())
	assert_eq(sim.advance, 0.0)
	sim.orc.x = 500.0; assert_almost_eq(sim.advance, 0.5, 0.0001)
	sim.start()
	for i in 400: sim.step(1.0 / 60.0)
	assert_eq([sim.phase, sim.advance], [P.FINISHED, 1.0])

func test_death_wins_over_finish_same_frame() -> void:
	var l := LevelFactory.level(1000, 500); l.obstacles = [LevelFactory.obstacle(455, 40, 50)]
	var sim := RunSimulation.new(l, GameConfig.new()); sim.start()
	sim.orc.x = 452.0
	sim.step(1.0 / 60.0)
	assert_eq(sim.phase, P.DYING)

func test_pause_and_resume_restore_phase() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.pause(); assert_eq(sim.phase, P.READY)  # en READY no hay Pausa
	sim.start(); sim.step(0.1); sim.pause()
	var x := sim.orc.x
	for i in 10: sim.step(0.05)
	assert_eq([sim.phase, sim.orc.x], [P.PAUSED, x])
	sim.resume(); assert_eq(sim.phase, P.PLAYING)

func test_pause_during_countdown_keeps_time_left() -> void:
	var l := LevelFactory.level(7920, 7920); l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new()); sim.start()
	while sim.phase != P.COUNTDOWN: sim.step(1.0 / 60.0)
	sim.step(0.5); sim.pause(); sim.step(0.5); sim.resume()
	assert_eq(sim.phase, P.COUNTDOWN); assert_almost_eq(sim.countdown_left, 1.0, 0.02)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_run_simulation_finish_pause.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. La Meta se comprueba tras los Peligros: si `x + ancho ≥ finish.x`, `x = finish.x − ancho`, `vx = 0` y fase FINISHED. El getter `advance` usa la fórmula de las restricciones globales y devuelve 1,0 en FINISHED. La Pausa guarda la fase previa y en PAUSED `step` no hace nada.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_run_simulation_finish_pause.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: Meta, Avance al 100 % y Pausa`.

### Tarea 12: Tierras Tóxicas 1, Avisos de tutorial y piloto automático

**Archivos:**
- Modificar: `mundos/tierras_toxicas/niveles/nivel_01.tres`, con la geometría de `createToxicLevel1` en `LevelGenerator.kt` (2 Tramos, 2 Obstáculos, 2 Fosos y 4 Avisos), copiada tal cual
- Modificar: `scripts/core/run_simulation.gd`
- Crear: `tests/helpers/autopilot.gd`
- Test: `tests/unit/test_tutorial.gd`, `tests/unit/test_level_tierras_toxicas_1.gd`

**Interfaces que produce:**
- `func dismiss_tutorial() -> void`
- `class_name Autopilot`, con `static func play(sim: RunSimulation, max_steps := 4500) -> void`: porta el bucle de `allSevenLevels_areFullyPlayable…` (`GameEngineTest.kt`), con las mismas distancias de disparo y la misma `triggerVy` de 450 o 60. Cierra los Avisos y se detiene al salir de PLAYING o TUTORIAL_PAUSED.

- [ ] **Paso 1: test que falla**

```gdscript
# test_tutorial.gd
extends GutTest
const P := RunSimulation.Phase
var tt1: LevelData

func before_all() -> void:
	tt1 = load("res://mundos/tierras_toxicas/niveles/nivel_01.tres")

func test_tutorial_pauses_with_runway() -> void:  # tutorialTrigger_…
	var sim := RunSimulation.new(tt1, GameConfig.new()); sim.start()
	var steps := 0
	while sim.phase == P.PLAYING and steps < 200: sim.step(1.0 / 60.0); steps += 1
	assert_eq(sim.phase, P.TUTORIAL_PAUSED); assert_not_null(sim.active_tutorial)
	var x := sim.orc.x
	assert_gt(tt1.obstacles[0].x - (x + 44.0), 300.0)
	sim.jump(); for i in 10: sim.step(0.03)
	assert_eq([sim.phase, sim.orc.x], [P.TUTORIAL_PAUSED, x])
	sim.dismiss_tutorial()
	assert_eq(sim.phase, P.PLAYING); assert_null(sim.active_tutorial)
	for i in 36: sim.step(1.0 / 60.0)
	assert_eq(sim.phase, P.PLAYING); assert_gt(sim.orc.x, x + 200.0)

func test_each_tutorial_once_per_run_even_after_death() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new()); sim.start()
	var shown := 0
	for i in 2000:  # sin saltar: muere en el tronco, reaparece y vuelve a morir
		if sim.phase == P.TUTORIAL_PAUSED: sim.dismiss_tutorial()
		for e: RunEvent in sim.step(1.0 / 60.0):
			if e.kind == RunEvent.Kind.TUTORIAL_SHOWN: shown += 1
		if sim.lives <= 3: break
	assert_eq(shown, 1)

func test_new_run_shows_tutorials_again() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new()); sim.start()
	while sim.phase == P.PLAYING: sim.step(1.0 / 60.0)
	var again := RunSimulation.new(tt1, GameConfig.new()); again.start()
	while again.phase == P.PLAYING: again.step(1.0 / 60.0)
	assert_eq(again.phase, P.TUTORIAL_PAUSED)
```

```gdscript
# test_level_tierras_toxicas_1.gd
extends GutTest
var lvl: LevelData

func before_all() -> void:
	lvl = load("res://mundos/tierras_toxicas/niveles/nivel_01.tres")

func test_structure() -> void:  # parte de Tierras Tóxicas 1 de allSevenLevels_haveExpectedStructure…
	assert_eq([lvl.obstacles.size(), lvl.pits.size(), lvl.tutorial.size(), lvl.terrain.size()], [2, 2, 4, 2])
	assert_eq([lvl.pits[0].is_long, lvl.pits[1].is_long], [false, true])
	assert_gte(lvl.obstacles[0].x - lvl.tutorial[0].trigger_x, 380.0)
	assert_gte(lvl.pits[0].x - lvl.tutorial[1].trigger_x, 380.0)
	assert_gte(lvl.pits[1].x - lvl.tutorial[2].trigger_x, 380.0)
	assert_gt(lvl.terrain[1].start_y - lvl.terrain[0].end_y, 10.0)
	assert_gte(lvl.terrain[1].start_x - lvl.tutorial[3].trigger_x, 380.0)
	assert_eq(lvl.tutorial[0].title, "SALTO BÁSICO")

func test_completable_without_damage() -> void:
	var sim := RunSimulation.new(lvl, GameConfig.new()); sim.start()
	Autopilot.play(sim)
	assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5])
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_tutorial.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
  - **Avisos:** se comprueban después de la Meta. Un `Dictionary` de ids mostrados vive en la simulación y **no** se vacía al reaparecer.
  - **`dismiss_tutorial()`:** pasa de TUTORIAL_PAUSED a PLAYING.
  - **Datos:** escribir la geometría en `nivel_01.tres` y el piloto automático.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_tutorial.gd` y luego `-gselect=test_level_tierras_toxicas_1.gd`. Esperado: `All tests passed!` en los dos.
- [ ] **Paso 5:** commit `H2: Tierras Tóxicas 1 y Avisos una vez por Partida`.

### Tarea 13: mapa de entradas y `TouchZones`

**Archivos:**
- Modificar: `project.godot`. En `[input]`, `jump` con la barra espaciadora y `ability` sin teclas. En `[input_devices]`, `pointing/emulate_touch_from_mouse=true`.
- Crear: `scripts/game/touch_zones.gd`
- Test: `tests/unit/test_touch_zones.gd`

**Interfaces que produce:** `class_name TouchZones extends Control`, `signal jump_pressed`, `signal ability_pressed`, `func process_touch(ev: InputEventScreenTouch) -> void` (llamada desde `_input`) y la acción `jump` en `_unhandled_input`, que también emite `jump_pressed`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
var tz: TouchZones

func _touch(x: float, index := 0) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new(); e.pressed = true; e.position = Vector2(x, 300); e.index = index; return e

func before_each() -> void:
	tz = add_child_autofree(TouchZones.new()); tz.size = Vector2(1280, 720); watch_signals(tz)

func test_actions_exist() -> void:
	assert_true(InputMap.has_action("jump")); assert_true(InputMap.has_action("ability"))

func test_right_half_jumps_left_half_ability() -> void:
	tz.process_touch(_touch(900)); tz.process_touch(_touch(100))
	assert_signal_emit_count(tz, "jump_pressed", 1); assert_signal_emit_count(tz, "ability_pressed", 1)

func test_two_simultaneous_touches_emit_two_jumps() -> void:
	tz.process_touch(_touch(900, 0)); tz.process_touch(_touch(1000, 1))
	assert_signal_emit_count(tz, "jump_pressed", 2)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_touch_zones.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. Solo cuentan los toques `pressed`. El límite está en `size.x / 2`.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_touch_zones.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: acciones jump/ability y zonas táctiles`.

### Tarea 14: `WorldSpace` y `CameraRig`

**Archivos:**
- Crear: `scripts/render/world_space.gd`, `scripts/game/camera_rig.gd`
- Test: `tests/unit/test_camera.gd`

**Interfaces que produce:**
- `class_name WorldSpace`: `static func to_view(p: Vector2) -> Vector2` y `static func rect_to_view(x: float, base_y: float, w: float, h: float) -> Rect2`.
- `class_name CameraRig extends Camera2D`:
  - `var cam_y: float`
  - `static func zoom_for(viewport: Vector2) -> float`: `maxf(viewport.y / 600.0, 0.34)`.
  - `static func center_for(orc_x: float, cam_y: float, viewport: Vector2) -> Vector2`
  - `func follow(orc_x: float, ground_y: float, dt: float) -> void`: `cam_y += (ground_y · 0,68 − cam_y) · clampf(dt · 6, 0, 1)` y después aplica zoom y posición.
  - `func snap(orc_x: float, ground_y: float) -> void`: `cam_y = ground_y · 0,68`.

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest

func _screen(world_view: Vector2, center: Vector2, vp: Vector2) -> Vector2:
	return (world_view - center) * CameraRig.zoom_for(vp) + vp / 2.0

func test_to_view_inverts_y() -> void:
	assert_eq(WorldSpace.to_view(Vector2(10, 52)), Vector2(10, -52))
	assert_eq(WorldSpace.rect_to_view(100, 0, 50, 68), Rect2(100, -68, 50, 68))

func test_zoom() -> void:
	assert_eq([CameraRig.zoom_for(Vector2(1280, 720)), CameraRig.zoom_for(Vector2(1280, 150))], [1.2, 0.34])

func test_center_reproduces_kotlin_framing() -> void:
	var vp := Vector2(1280, 720)
	var c := CameraRig.center_for(1000.0, 0.0, vp)
	assert_almost_eq(_screen(Vector2(1000, 0), c, vp), Vector2(0.17 * 1280, 0.81 * 720), Vector2(0.01, 0.01))

func test_center_keeps_framing_on_wide_screens() -> void:
	for vp: Vector2 in [Vector2(1560, 720), Vector2(1280, 960)]:
		var c := CameraRig.center_for(3000.0, 34.0, vp)
		assert_almost_eq(_screen(Vector2(3000, -34), c, vp), Vector2(0.17 * vp.x, 0.81 * vp.y), Vector2(0.01, 0.01))

func test_follow_smoothing() -> void:
	var cam: CameraRig = add_child_autofree(CameraRig.new())
	cam.follow(0.0, 100.0, 1.0 / 60.0)
	assert_almost_eq(cam.cam_y, 6.8, 0.001)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_camera.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar `center_for` con las fórmulas de `docs/arquitectura.md` §3: `x = orc_x + 0,33·W/s` e `y = −cam_y − 0,31·H/s`.
- [ ] **Paso 4:** `tools/run-tests.sh -gselect=test_camera.gd`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H2: WorldSpace y cámara con el encuadre de Kotlin`.

### Tarea 15: `game.tscn` jugable con formas simples

**Archivos:**
- Crear: `scenes/game/game.tscn`, `scenes/game/level.tscn`, `scenes/player/orc.tscn`
- Crear: `scripts/game/game_session.gd`, `scripts/game/level_view.gd`, `scripts/game/orc_view.gd`
- Modificar: `project.godot` (`run/main_scene="res://scenes/game/game.tscn"`)
- Test: `tests/scenes/test_game_session.gd`

**Interfaces:**
- Usa: `RunSimulation`, `TouchZones`, `CameraRig`, `WorldSpace` y `GameState`.
- Produce:
  - `LevelView`: `func show_level(level: LevelData, world_id: StringName) -> void` y `func follow(view_rect: Rect2) -> void`. `world_id` lo usan los fondos en la Tarea 19.
  - `OrcView`: `func show_avatar(model: OrcModelData, skin: SkinData) -> void` y `func update_pose(orc: OrcState, phase: RunSimulation.Phase, death_progress: float) -> void`.
  - `GameSession`:
    - `func setup(params: Dictionary) -> void`, con las claves `world_id` y `number` (por defecto `&"tierras_toxicas"` y `1`).
    - `var sim: RunSimulation`
    - `func handle_back() -> bool`
    - `func on_tap(kind: StringName) -> void`, conectado a `TouchZones` (`&"jump"` o `&"ability"`).
    - `signal run_event(e: RunEvent)`

- [ ] **Paso 1: test que falla**

```gdscript
extends GutTest
const P := RunSimulation.Phase
var session: Node
var original_path: String

func before_each() -> void:
	original_path = SaveManager.save_path; SaveManager.save_path = "user://tests/session.json"
	DirAccess.make_dir_recursive_absolute("user://tests"); GameState.reload()
	session = add_child_autofree(load("res://scenes/game/game.tscn").instantiate())

func after_each() -> void:
	SaveManager.save_path = original_path; GameState.reload()

func test_defaults_to_toxic_1() -> void:
	assert_eq(session.sim.level.display_name, "Tierras Tóxicas • Nivel 1")

func test_first_tap_starts_then_jumps() -> void:
	session.on_tap(&"jump"); assert_eq(session.sim.phase, P.PLAYING)
	session.on_tap(&"jump"); assert_eq(session.sim.orc.vy, 960.0)

func test_tap_that_dismisses_tutorial_does_not_jump() -> void:
	session.on_tap(&"jump")
	while session.sim.phase == P.PLAYING: session._physics_process(1.0 / 60.0)
	session.on_tap(&"jump")
	assert_eq([session.sim.phase, session.sim.orc.vy, session.sim.orc.grounded], [P.PLAYING, 0.0, true])

func test_finished_marks_level_completed() -> void:
	session.on_tap(&"jump"); session.sim.orc.x = 6300.0; session.sim.orc.y = 52.0
	for i in 60: session._physics_process(1.0 / 60.0)
	assert_eq(GameState.progress.level_state(&"tierras_toxicas", 1), PlayerProgress.LevelState.COMPLETED)

func test_handle_back_pauses_and_resumes() -> void:
	assert_false(session.handle_back())  # READY: el router vuelve al selector
	session.on_tap(&"jump")
	assert_true(session.handle_back()); assert_eq(session.sim.phase, P.PAUSED)
	assert_true(session.handle_back()); assert_eq(session.sim.phase, P.PLAYING)

func test_app_paused_pauses_run() -> void:
	session.on_tap(&"jump")
	session._notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(session.sim.phase, P.PAUSED)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_game_session.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
  - **Árbol de la escena:** el de `docs/arquitectura.md` §7, sin overlays todavía.
  - **`_physics_process`:** llama a `sim.step(delta)` y reenvía cada evento por `run_event`. Con `FINISHED`, llama a `GameState.complete_level(world_id, number)`. Tras `RESPAWNED`, `camera.snap(...)`; en el resto de fotogramas, `camera.follow(...)`.
  - **`_process`:** actualiza las vistas.
  - **`on_tap`, según la fase:**
    - READY: `start()`.
    - PLAYING y `&"jump"`: `jump()`.
    - TUTORIAL_PAUSED: `dismiss_tutorial()`, con cualquier toque y sin saltar.
    - PAUSED: `resume()`, provisional hasta la Tarea 30.
    - FINISHED o GAME_OVER: una Partida nueva, provisional.
  - **Segundo plano:** con `NOTIFICATION_APPLICATION_PAUSED` y `NOTIFICATION_APPLICATION_FOCUS_OUT`, `pause()`.
  - **Vistas provisionales:** `LevelView` y `OrcView` dibujan rectángulos con `WorldSpace`, como el prototipo. Un `Label` provisional muestra la fase, las Vidas y el Avance.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, `tools/export-apk-debug.sh` e instalar en el emulador. Esperado: Tierras Tóxicas 1 se juega de la salida a la Meta, con Avisos, Muerte, Cuenta atrás y Meta.
- [ ] **Paso 5:** commit `H2: game.tscn jugable con formas simples como escena principal`.

---

# H3. Los 7 Niveles

**Se comprueba con:** la suite en verde. Cada Nivel carga desde su `.tres`, tiene la estructura de `docs/paridad.md` y el piloto automático lo completa con 5 Vidas.

### Tarea 16: los 6 Niveles restantes (una subtarea y un commit por Nivel)

Las subtareas son independientes y admiten un subagente cada una.

**Archivos:** `mundos/<mundo>/niveles/nivel_NN.tres`, con la geometría de la función de `LevelGenerator.kt` copiada tal cual. Test: `tests/unit/test_level_<mundo>_<n>.gd`.

| Sub | Archivo | Función de Kotlin | Tramos | Obstáculos | Fosos (corto/largo) | Techos |
| --- | --- | --- | --- | --- | --- | --- |
| 16a | `tierras_toxicas/niveles/nivel_02.tres` | `createToxicLevel2` | 1 | 7 | 2 / 2 | 0 |
| 16b | `tierras_toxicas/niveles/nivel_03.tres` | `createToxicLevel3` | 8 | 6 | 2 / 3 | 0 |
| 16c | `tierras_toxicas/niveles/nivel_04.tres` | `createToxicLevel4` | 8 | 8 | 1 / 1 | 0 |
| 16d | `cuevas/niveles/nivel_01.tres` | `createCaveLevel1` | 1 | 6 | 2 / 2 | 4 |
| 16e | `cuevas/niveles/nivel_02.tres` | `createCaveLevel2` | 1 | 7 | 2 / 3 | 4 |
| 16f | `cuevas/niveles/nivel_03.tres` | `createCaveLevel3` | 8 | 6 | 0 / 1 | 6 |

Cada subtarea:

- [ ] **Paso 1:** escribir el test con los valores de su fila.

```gdscript
extends GutTest
const PATH := "res://mundos/tierras_toxicas/niveles/nivel_02.tres"
const EXPECT := [1, 7, 2, 2, 0]  # tramos, obstáculos, fosos cortos, fosos largos, techos

func test_structure() -> void:
	var l: LevelData = load(PATH)
	var short := l.pits.filter(func(p: PitData) -> bool: return not p.is_long).size()
	assert_eq([l.terrain.size(), l.obstacles.size(), short, l.pits.size() - short, l.ceilings.size()], EXPECT)

func test_completable_without_damage() -> void:
	var sim := RunSimulation.new(load(PATH), GameConfig.new()); sim.start()
	Autopilot.play(sim)
	assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5])
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_level_<mundo>_<n>.gd`. Esperado: FAIL en `test_structure`, porque la geometría está vacía.
- [ ] **Paso 3:** copiar los Tramos, Obstáculos (con su `visual`), Fosos (con su `base_y`) y Techos de la función de Kotlin, con los ids de Kotlin.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H3: <Mundo> <n> (<nombre>)`.

### Tarea 17: validación de los 7 Niveles

**Archivos:** test `tests/unit/test_all_levels.gd`.

- [ ] **Paso 1: test que falla.** El resto de `allSevenLevels_haveExpectedStructure…` y `allSevenLevels_areFullyPlayable…` recorriendo el catálogo, más la buena forma de cada Nivel.

```gdscript
extends GutTest
var cat: GameCatalog

func before_all() -> void:
	cat = load("res://data/catalogo.tres")

func _lvl(w: int, n: int) -> LevelData:
	return cat.worlds[w].level(n)

func test_cross_level_structure() -> void:
	var t1 := _lvl(0, 1); var t2 := _lvl(0, 2); var t3 := _lvl(0, 3); var t4 := _lvl(0, 4)
	var c1 := _lvl(1, 1); var c2 := _lvl(1, 2); var c3 := _lvl(1, 3)
	assert_lt(t1.total_length, t2.total_length)
	var slope := func(s: TerrainSegmentData) -> bool: return TerrainProfile.is_slope(s)
	assert_true(t3.terrain.any(slope))
	var vis := func(l: LevelData, v: ObstacleData.Visual) -> bool: return l.obstacles.any(func(o: ObstacleData) -> bool: return o.visual == v)
	assert_true(vis.call(t2, ObstacleData.Visual.CUT_LOG) and vis.call(t2, ObstacleData.Visual.MOSSY_STONE))
	var max_t2: float = t2.obstacles.map(func(o: ObstacleData) -> float: return o.height).max()
	assert_gte(t4.obstacles.filter(func(o: ObstacleData) -> bool: return o.height >= max_t2 * 1.5).size(), 3)
	assert_false(c1.ceilings.is_empty())
	var min_cy := func(l: LevelData) -> float: return l.ceilings.map(func(c: CeilingData) -> float: return c.ceiling_y).min()
	assert_lt(min_cy.call(c2), min_cy.call(c1))
	assert_true(vis.call(c1, ObstacleData.Visual.STALAGMITE) and vis.call(c1, ObstacleData.Visual.CAVE_BOULDER))
	assert_true(c3.terrain.any(slope))
	var big_drop := false
	for i in c3.terrain.size() - 1: big_drop = big_drop or c3.terrain[i].end_y - c3.terrain[i + 1].start_y >= 100.0
	assert_true(big_drop)

func test_every_level_completable() -> void:
	for w: WorldData in cat.worlds:
		for l: LevelData in w.levels:
			var sim := RunSimulation.new(l, cat.config); sim.start(); Autopilot.play(sim)
			assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5], l.display_name)

func test_levels_well_formed() -> void:
	for w: WorldData in cat.worlds:
		for l: LevelData in w.levels:
			for i in l.terrain.size() - 1: assert_eq(l.terrain[i].end_x, l.terrain[i + 1].start_x, l.display_name)
			assert_gte(l.terrain[-1].end_x, l.total_length + 400.0, l.display_name)
			assert_lt(l.finish.x, l.total_length, l.display_name)
```

- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_all_levels.gd`. Esperado: FAIL si falta algún Nivel. Si todos pasan a la primera, es que la Tarea 16 ya los cubre: anótalo en el commit.
- [ ] **Paso 3:** corregir los datos que fallen, nunca los asserts.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H3: validación de los 7 Niveles`.

---

# H4. Dibujo portado de `GameRenderer.kt`

**Se comprueba con:** la suite en verde y capturas del emulador puestas al lado de las de Kotlin: los 7 Niveles y los 4 Modelos con 2 Pieles distintas.

Norma de las tareas 18 a 22:
- Los *painters* son `class_name` con funciones `static` que dibujan sobre el `CanvasItem` recibido, en coordenadas de vista (`WorldSpace`).
- Cada uno porta las funciones de `GameRenderer.kt` indicadas, traduciendo `DrawScope` a `draw_*`.
- Lo que tiene lógica va en funciones puras con test.
- El dibujo se cubre con un *smoke test*: un `Node2D` de prueba llama al painter en `_draw()` y marca `drawn = true` al terminar. El test espera un fotograma y comprueba `drawn`. Además, captura del emulador.

### Tarea 18: paleta y colores del Orco

**Archivos:**
- Crear: `scripts/render/palette.gd`, con `class_name Palette` y una constante `Color` por cada `val` de `CrazyOrcPalette.kt` en `UPPER_SNAKE`. Ejemplos: `TOXIC_SKY_TOP = Color("09070F")`, `PANEL_DARK = Color("121016EB")` (el alfa de Kotlin va al final), `GOLD_TRIM = Color("C89B3C")`.
- Crear: `scripts/render/orc_painter.gd`, por ahora solo con `static func colors(model: OrcModelData, skin: SkinData) -> Dictionary`, que devuelve las claves `skin`, `shadow`, `highlight`, `war_paint`, `eye`, `outline`, `leather`, `iron`, `tusk` y `sclera`.
- Test: `tests/unit/test_palette.gd`

- [ ] **Paso 1: test que falla:** `test_palette_matches_kotlin` comprueba `TOXIC_SKY_TOP`, `PIT_VOID`, `ORC_TUSK`, `PANEL_DARK` y `GOLD_BRIGHT` contra sus hex. `test_orc_colors` comprueba que `colors(kragor, carmesi)` da `skin == Color("7C3232")`, `war_paint == Color("2B221D")` y `eye == Color("FF5252")`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_palette.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar copiando las constantes de `CrazyOrcPalette.kt`.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H4: paleta del mundo y colores del Orco`.

### Tarea 19: fondos, Terreno, Escalones y Fosos

**Archivos:**
- Crear: `scripts/render/backdrop_painter.gd`, con `static func draw(c: CanvasItem, world_id: StringName, view: Rect2, cam_x: float) -> void`. Porta `drawDarkFantasyBackground` (`GameRenderer.kt:109-274`).
- Crear: `scripts/render/terrain_painter.gd`, con `static func draw(c: CanvasItem, level: LevelData, from_x: float, to_x: float, world_id: StringName) -> void`. Porta `drawTexturedGroundWithPits` (`:275-476`).
- Modificar: `scripts/game/level_view.gd`. Añade `static func visible_range(view: Rect2, margin := 200.0) -> Vector2` y deja de dibujar rectángulos.
- Test: `tests/unit/test_level_view.gd`, `tests/scenes/test_painters_smoke.gd`

- [ ] **Paso 1: test que falla:**
  - `test_visible_range`: `visible_range(Rect2(1000, -600, 1067, 600))` da `Vector2(800, 2267)`.
  - `test_backdrop_draws_both_worlds` y `test_terrain_draws_all_levels` (smoke).
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_level_view.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. `LevelView._draw()` llama a los dos painters con el rango visible.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, captura de Tierras Tóxicas 3 y Cuevas 3.
- [ ] **Paso 5:** commit `H4: fondos, Terreno, Escalones y Fosos`.

### Tarea 20: Techos, Obstáculos y Meta

**Archivos:**
- Crear: `scripts/render/ceiling_painter.gd`, con `static func draw(c: CanvasItem, ceilings: Array[CeilingData], from_x: float, to_x: float) -> void`. Porta `:477-561`.
- Crear: `scripts/render/obstacle_painter.gd`, con `static func draw(c: CanvasItem, o: ObstacleData) -> void`. Porta `:562-850`, los 4 visuales.
- Crear: `scripts/render/finish_painter.gd`, con `static func draw(c: CanvasItem, finish: Vector2, cfg: GameConfig) -> void`. Porta `:851-940`.
- Modificar: `scripts/game/level_view.gd`
- Test: `tests/scenes/test_painters_smoke.gd`

- [ ] **Paso 1: test que falla:** `test_draws_each_obstacle_visual`, `test_draws_ceilings` y `test_draws_finish` (smoke).
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_painters_smoke.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, capturas de Tierras Tóxicas 4, Cuevas 1 y Cuevas 2.
- [ ] **Paso 5:** commit `H4: Techos, Obstáculos y Meta`.

### Tarea 21: Orcos y poses

**Archivos:**
- Modificar: `scripts/render/orc_painter.gd`. Añade `static func draw(c: CanvasItem, model: OrcModelData, skin: SkinData, pose: OrcPose, rect: Rect2) -> void`, que porta `drawFierceOrc` (`:941-1282`), y `static func draw_head(c: CanvasItem, model: OrcModelData, skin: SkinData, rect: Rect2) -> void`, que porta `drawOrcHeadIcon` (`:1283-`).
- Crear: `scripts/render/orc_pose.gd`, con `class_name OrcPose extends RefCounted`, `enum Kind { RUN, JUMP, DEATH }`, `var kind: Kind`, `var anim_time: float` y `var death_progress: float`.
- Modificar: `scripts/game/orc_view.gd`. Añade `static func pose_for(orc: OrcState, phase: RunSimulation.Phase, death_progress: float) -> OrcPose` y dibuja con `OrcPainter`.
- Test: `tests/unit/test_orc_pose.gd` y smoke

- [ ] **Paso 1: test que falla:**
  - `test_pose_for`: en el suelo y PLAYING da RUN con el `anim_time` del Orco; en el aire, JUMP; en DYING, DEATH con `death_progress`.
  - `test_draws_each_model_and_head` (smoke de los 4 Modelos).
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_orc_pose.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, captura de los 4 Modelos (cambiándolos en `GameState`).
- [ ] **Paso 5:** commit `H4: 4 Modelos de Orco con su Piel y sus poses`.

### Tarea 22: indicador de toque

**Archivos:**
- Crear: `scripts/game/tap_feedback.gd`, con `class_name TapFeedback extends Node2D`, `func show_at(screen_pos: Vector2) -> void` y `static func curve(t_ms: float) -> Vector2`. `curve` devuelve `(escala, alfa)`: escala de 0,82 a 1,25 en 220 ms y alfa de 0,85 a 0 en 680 ms.
- Modificar: `scenes/game/game.tscn`, `game_session.gd` (llama a `show_at` en cada salto)
- Test: `tests/unit/test_tap_feedback.gd`

- [ ] **Paso 1: test que falla:** `test_curve`: `curve(0)` da `(0,82, 0,85)`, `curve(220).x` da 1,25 y `curve(680).y` da 0.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_tap_feedback.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. Las curvas son *ease out*, como `FastOutSlowInEasing`; la forma (anillo y flecha) sale de `GameScreen.kt`.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!` Después, prueba en el emulador.
- [ ] **Paso 5:** commit `H4: indicador de toque`.

---

# H5. Pantallas, navegación y botón Atrás

**Se comprueba con:** la suite en verde. En el emulador se recorre todo: splash, menú, Avatar, selector, Partida (Siguiente nivel, Reintentar, Niveles, Pausa y Game Over), con Atrás en cada pantalla según la regla 14.

Todas las pantallas usan solo `ui/theme.tres`. Ningún `theme_override_*`; la Tarea 33 lo vigila.

### Tarea 23: autoload `SceneRouter`

**Archivos:**
- Crear: `scripts/autoload/scene_router.gd`, `tests/helpers/stub_screen.tscn` y su script (un `Control` con `setup()`, `handle_back()` configurable y registro de las llamadas)
- Modificar: `project.godot` (`SceneRouter`, el tercer autoload)
- Test: `tests/scenes/test_scene_router.gd`

**Interfaces que produce:**
- `var routes: Dictionary` (ruta → ruta de la escena), con `&"main_menu"`, `&"avatar_selection"`, `&"level_selector"` y `&"game"`
- `var quit_callable: Callable`, por defecto `get_tree().quit`
- `signal navigated(route: StringName, params: Dictionary)`
- `func go_to(route: StringName, params := {}) -> void`, `func replace(route: StringName, params := {}) -> void`, `func reset_to(route: StringName, params := {}) -> void`, `func back() -> void`
- `func current() -> Node`, `func depth() -> int`

Las pantallas apiladas se sacan del árbol sin liberarse, y `back()` las reinserta. `reset_to` libera la pila y también `get_tree().current_scene` (el splash).

- [ ] **Paso 1: test que falla**
  - `test_go_to_back_replace_reset_to`: tras `go_to(a)`, `go_to(b)` y `back()`, la actual es `a` y la profundidad 1. `replace(b)` mantiene la profundidad 1. `reset_to(a)` deja la profundidad en 1.
  - `test_setup_before_ready`: el stub registra `setup` antes que `_ready`.
  - `test_back_asks_screen_first`: con `handle_back()` devolviendo `true`, la profundidad no cambia.
  - `test_back_at_root_quits`: `quit_callable` se llama una vez.
  - `test_quit_requested_once`: dos `back()` seguidos en la raíz llaman a `quit_callable` una sola vez.
  - `test_back_with_empty_stack_does_nothing`: el caso del splash.
  - `test_go_back_notification_calls_back`: `_notification(NOTIFICATION_WM_GO_BACK_REQUEST)`.
  - `test_navigated_signal`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_scene_router.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar. `ui_cancel` también llama a `back()`, para probar en escritorio.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: SceneRouter con pila y botón Atrás`.

### Tarea 24: splash

**Archivos:**
- Crear: `scenes/ui/splash.tscn`, `scripts/ui/splash.gd`
- Crear: `assets/co_vert.jpg` (copiado de `kotlin-original/.../drawable-nodpi/co_vert.jpg`)
- Modificar: `project.godot` (`run/main_scene` → splash)
- Test: `tests/scenes/test_splash.gd`

**Interfaces que produce:** `@export var min_seconds := 1.0`. Usa `ResourceLoader.load_threaded_request(CATALOG_PATH)` y la barra muestra el `progress` real. Al terminar y pasado el mínimo, llama a `SceneRouter.reset_to(&"main_menu")`.

- [ ] **Paso 1: test que falla:** `test_goes_to_main_menu_after_load_and_min_time`, con `min_seconds = 0.1`, rutas stub y `navigated` emitida con `&"main_menu"`. `test_not_before_min_time`: a 0,05 s todavía no ha navegado.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_splash.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar: logo y barra, sin textos de estado (decisión de la paridad).
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!` Después, arranque en el emulador.
- [ ] **Paso 5:** commit `H5: splash con carga real`.

### Tarea 25: menú principal

**Archivos:**
- Crear: `scenes/ui/main_menu.tscn`, `scripts/ui/main_menu.gd`
- Test: `tests/scenes/test_main_menu.gd`

Textos literales de `MainMenuScreen.kt`: "CRAZY ORCS", "GUERRERO ACTIVO", "Piel: {piel}", "Seleccionar Avatar", "SELECCIONAR MUNDO", "Progreso: {n} / {total} niveles", "Niveles >" y "Elige un mundo para ver y desbloquear sus niveles". Se refresca con `GameState.progress_changed`.

- [ ] **Paso 1: test que falla** (con la ruta de guardado de tests y rutas stub):
  - `test_shows_active_warrior`: Grimjaw, "Señor de Guerra" y "Piel: Verde Clásico".
  - `test_world_progress`: tras `complete_level(&"cuevas", 1)`, aparece "Progreso: 1 / 3 niveles".
  - `test_world_card_navigates`: `navigated` con `(&"level_selector", {"world_id": &"cuevas"})`.
  - `test_avatar_button_navigates`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_main_menu.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: menú principal`.

### Tarea 26: selección de Avatar

**Archivos:**
- Crear: `scenes/ui/avatar_selection.tscn`, `scripts/ui/avatar_selection.gd`. La vista previa es un `OrcView` estático.
- Test: `tests/scenes/test_avatar_selection.gd`

Textos literales de `AvatarSelectionScreen.kt`: "Atrás", "SELECCIÓN DE AVATAR", "1. MODELO DE ORCO", "2. COLOR DE PIEL DE {MODELO EN MAYÚSCULAS}" y "Piel: {piel}". El botón "Atrás" llama a `SceneRouter.back()`.

- [ ] **Paso 1: test que falla:**
  - `test_select_model_updates_state`.
  - `test_skin_header`: "2. COLOR DE PIEL DE KRAGOR".
  - `test_select_skin_for_active_model`.
  - `test_back_button_calls_router`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_avatar_selection.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: selección de Avatar`.

### Tarea 27: selector de niveles

**Archivos:**
- Crear: `scenes/ui/level_selector.tscn`, `scripts/ui/level_selector.gd` (con `setup({"world_id": …})`)
- Test: `tests/scenes/test_level_selector.gd`

Textos literales de `LevelSelectorScreen.kt`: nombre del Mundo en mayúsculas, "Superados: {n}/{total} • Selecciona nivel", "BLOQUEADO" / "DISPONIBLE" / "SUPERADO", "X" para los bloqueados, "Supera el Nivel {n−1} para desbloquear", "Nivel seleccionado: {short_label}" y "Comenzar".

- [ ] **Paso 1: test que falla:**
  - `test_states_and_texts`: con Tierras Tóxicas 1 Superado, el 1 está SUPERADO, el 2 DISPONIBLE y el 3 BLOQUEADO con "Supera el Nivel 2 para desbloquear".
  - `test_preselects_next_available`: el 2.
  - `test_preselects_last_when_complete`: con los 4 Superados, el 4.
  - `test_tap_on_locked_does_not_select`.
  - `test_start_navigates_to_game`: `navigated` con `(&"game", {"world_id": &"tierras_toxicas", "number": 2})`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_level_selector.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar usando `GameState.progress.preselected_level` y `level_state`.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: selector de niveles con la Preselección nueva`.

### Tarea 28: HUD

**Archivos:**
- Crear: `scenes/ui/hud.tscn`, `scripts/ui/hud.gd`
- Test: `tests/scenes/test_hud.gd`

**Interfaces que produce:** `signal pause_pressed`, `func show_run(level: LevelData, model: OrcModelData, skin: SkinData) -> void` y `func update_run(lives: int, advance: float) -> void`. La etiqueta es `"{display_name} • META: {roundi(advance·100)}%"` y las Vidas se dibujan como cabezas con `OrcPainter.draw_head`.

- [ ] **Paso 1: test que falla:**
  - `test_lives_heads`: con `update_run(3, …)` hay 3 cabezas.
  - `test_label_and_percent`: con 0,5 aparece "Tierras Tóxicas • Nivel 1 • META: 50%".
  - `test_shows_100_at_finish`.
  - `test_pause_button_emits`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_hud.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: HUD con Pausa, Vidas y Avance`.

### Tarea 29: overlays

**Archivos:** `scenes/ui/overlays/{ready_panel,countdown,pause_panel,tutorial_panel,finished_panel,game_over_panel}.tscn` y sus scripts en `scripts/ui/overlays/`. Test: `tests/scenes/test_overlays.gd`.

**Interfaces y textos que produce:**
- `ReadyPanel.show_for(model_name: String, level_name: String)`, `signal start_pressed`. Textos: "{Modelo} • {nivel}", "Toca la mitad derecha de la pantalla para saltar / doble salto" y "Start".
- `Countdown.show_left(left: float, total: float)`: muestra `str(ceili(left / (total / 3.0)))`, es decir, 3, 2 y 1.
- `PausePanel`: `signal resume_pressed`, `retry_pressed`, `levels_pressed` y `menu_pressed`. Textos: "Pausa", "Continuar", "Reintentar", "Niveles" y "Menú".
- `TutorialPanel.show_trigger(t: TutorialTriggerData)`, `signal dismissed`, con cualquier toque en todo el panel. Texto fijo: "Toca cualquier lugar de la pantalla para continuar".
- `FinishedPanel.show_result(model_name: String, level_name: String, has_next: bool)`, `signal next_pressed`, `retry_pressed` y `levels_pressed`. Textos: "¡NIVEL SUPERADO!", "{Modelo} ha superado {nivel}.", "Siguiente Nivel", "Reintentar" y "Niveles".
- `GameOverPanel`: `signal retry_pressed` y `levels_pressed`. Textos: "GAME OVER", "Reintentar" y "Niveles".

- [ ] **Paso 1: test que falla:** un test por panel con sus textos y señales. Además, `test_countdown_3_2_1` (con `left` de 1,5, 0,9 y 0,2 da "3", "2" y "1") y `test_finished_hides_next_when_last`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_overlays.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H5: overlays de Partida`.

### Tarea 30: conectar la Partida

**Archivos:**
- Modificar: `scenes/game/game.tscn`, `scripts/game/game_session.gd`. Quita el `Label` y los toques provisionales de la Tarea 15 y añade HUD y overlays.
- Test: `tests/scenes/test_game_flow.gd`

**Interfaces que usa:** Tareas 23, 28 y 29. `handle_back()` aplica la regla 14:
- En PLAYING, COUNTDOWN o TUTORIAL_PAUSED: `pause()` y devuelve `true`.
- En PAUSED: `resume()` y devuelve `true`.
- En el resto: devuelve `false`.

Los botones hacen esto:
- **Reintentar:** `SceneRouter.replace(&"game", mismos params)`.
- **Siguiente Nivel:** `replace` con `number + 1`.
- **Niveles:** `SceneRouter.back()`.
- **Menú:** `SceneRouter.reset_to(&"main_menu")`.

- [ ] **Paso 1: test que falla:**
  - `test_back_by_phase`: recorre las 6 fases de la regla 14.
  - `test_retry_replaces_with_full_lives`.
  - `test_next_level_replaces_game`: `number` 2.
  - `test_menu_resets_to_main_menu`.
  - `test_game_over_shows_panel_not_menu`: con `max_lives` 1, la Muerte muestra el `GameOverPanel` y la navegación no cambia.
  - `test_tutorial_panel_dismiss_resumes_without_jump`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_game_flow.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, en el emulador, el recorrido completo pulsando Atrás en cada pantalla.
- [ ] **Paso 5:** commit `H5: Partida conectada con overlays y router`.

### Tarea 31: área segura y tamaño táctil

**Archivos:**
- Crear: `scripts/ui/safe_area.gd`, con `class_name SafeArea` y `static func margins(screen_px: Vector2i, safe_px: Rect2i, viewport: Vector2) -> Vector4`, que devuelve izquierda, arriba, derecha y abajo en unidades. Lo usa un `MarginContainer` en `hud.tscn` y en los overlays.
- Test: `tests/scenes/test_touch_and_safe_area.gd`

- [ ] **Paso 1: test que falla:**
  - `test_margins`: con pantalla `2400×1080`, área segura `Rect2i(100, 0, 2300, 1080)` y viewport `Vector2(1600, 720)`, da `Vector4(66.67, 0, 0, 0)` con margen de ±0,01.
  - `test_buttons_at_least_84_units`: instancia cada escena de `scenes/ui/` y comprueba que todos sus `Button` tienen `size.y ≥ 84`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_touch_and_safe_area.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar `SafeArea` y conectarlo con `DisplayServer.get_display_safe_area()`. La altura mínima de los botones sale del theme (Tarea 32) o de un `custom_minimum_size` en la escena (es layout, no estilo).
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!` Después, emulador con perfil de muesca.
- [ ] **Paso 5:** commit `H5: área segura y botones de 48 dp`.

---

# H6. Theme

**Se comprueba con:** la suite en verde, ninguna escena con estilos sueltos y capturas de todas las pantallas coherentes con Kotlin.

### Tarea 32: `ui/theme.tres` desde Kotlin

**Archivos:**
- Modificar: `ui/theme.tres`, `ui/DESIGN.md`
- Crear: `assets/fonts/`, solo si `Type.kt` usa fuentes propias
- Test: `tests/unit/test_theme.gd`

Variaciones de tipo (`type_variation`):
- `PanelDark`: fondo `Palette.PANEL_DARK`, borde de 2 px en `GOLD_TRIM` y radio de 18.
- `PanelCard`: fondo `PANEL_CARD`.
- `TitleLabel`: color `GOLD_BRIGHT` y negrita.
- `ActionButton`: fondo con el color de acción de `Color.kt` y texto `PARCHMENT_TEXT`.
- `OutlineButton`: borde de 1,5 px en `GOLD_TRIM` y texto `GOLD_BRIGHT`.

Los tamaños de letra salen de `Type.kt` y de los `sp` de cada pantalla.

- [ ] **Paso 1: test que falla:**
  - `test_variations_exist`: las 5 variaciones.
  - `test_panel_dark_colors`: el `StyleBoxFlat` de `PanelDark` usa `Palette.PANEL_DARK` y `GOLD_TRIM`.
  - `test_button_min_height_84`.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_theme.gd`. Esperado: FAIL.
- [ ] **Paso 3:** implementar el theme y documentar en `ui/DESIGN.md` cada color, su origen en Kotlin y su papel.
- [ ] **Paso 4:** el mismo comando. Esperado: `All tests passed!`
- [ ] **Paso 5:** commit `H6: theme.tres y DESIGN.md desde la paleta de Kotlin`.

### Tarea 33: ningún estilo suelto

**Archivos:**
- Test: `tests/unit/test_no_style_overrides.gd`
- Modificar: las escenas de `scenes/` que fallen, que pasan a usar `theme_type_variation`

- [ ] **Paso 1: test que falla:** `test_no_theme_overrides_in_scenes` recorre los `.tscn` de `res://scenes/` y falla si alguno contiene `theme_override_`. El mensaje del fallo dice qué archivo.
- [ ] **Paso 2:** `tools/run-tests.sh -gselect=test_no_style_overrides.gd`. Esperado: FAIL si quedan estilos sueltos de H5; si no, PASS.
- [ ] **Paso 3:** sustituir cada override por la variación del theme correspondiente.
- [ ] **Paso 4:** `tools/run-tests.sh`. Esperado: `All tests passed!` Después, capturas de todas las pantallas.
- [ ] **Paso 5:** commit `H6: pantallas solo con theme.tres`.

---

# H7. Paridad final

**Se comprueba con:** todas las filas de `docs/paridad.md` con "Comprobado" relleno y ninguna en "falta", y el juego probado en el emulador y en un móvil real.

### Tarea 34: recorrido de la paridad

**Archivos:** `docs/paridad.md`.

- [ ] **Paso 1:** con `superpowers:verification-before-completion`, ejecutar `tools/run-tests.sh` y `tools/export-apk-debug.sh`. Esperado: `All tests passed!` y `exit 0`.
- [ ] **Paso 2:** para cada fila, rellenar "Comprobado" con el test que la cubre (`archivo::test`) o "a mano (emulador)".
- [ ] **Paso 3:** cada fila en "falta" pasa a ser una tarea nueva con el formato de este plan, y se ejecuta antes de seguir.
- [ ] **Paso 4:** commit `H7: paridad comprobada`.

### Tarea 35: móvil real

- [ ] **Paso 1 (usuario):** instalar el APK en el móvil y jugar los 7 Niveles. Confirmar el tacto del salto, pendiente desde el paso 5, y Atrás en cada pantalla.
- [ ] **Paso 2:** confirmar o ajustar los "Valores validados" de `docs/paridad.md` y `data/game_config.tres`. Si cambia algún valor de `GameConfig`, actualizar `test_game_config_defaults_match_kotlin` y volver a pasar la suite.
- [ ] **Paso 3:** commit `H7: valores confirmados en móvil`.

### Tarea 36: limpieza

**Archivos:** borrar `prototypes/movimiento/` y `scenes/main.tscn`.

- [ ] **Paso 1:** `grep -rn "prototypes/movimiento\|scenes/main.tscn" project.godot scenes scripts`. Esperado: sin resultados.
- [ ] **Paso 2:** borrar los archivos.
- [ ] **Paso 3:** `tools/run-tests.sh` y `tools/export-apk-debug.sh`. Esperado: `All tests passed!` y `exit 0`.
- [ ] **Paso 4:** commit `H7: retira el prototipo`.
- [ ] **Paso 5:** paso 9 de `docs/migracion-kotlin.md`: etiqueta `kotlin-final` y `git rm -r kotlin-original` en una rama propia.
