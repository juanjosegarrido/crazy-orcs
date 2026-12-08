# Plan de implementación: migración de Crazy Orcs a Godot

**Objetivo:** el juego de `kotlin-original/` funcionando en Godot con paridad de comportamiento y con las mejoras decididas en `docs/paridad.md`.

**Referencias** (léelas antes de cada hito):
- `CONTEXT.md`: vocabulario (Mundo, Nivel, Orco, Peligro, Avance…) y las 14 reglas.
- `docs/paridad.md`: qué se conserva, mejora o descarta, con constantes exactas.
- `docs/arquitectura.md` y los ADR 0003 a 0008: capas, clases, interfaces y coordenadas.
- `prototypes/movimiento/movimiento.gd`: la física ya validada en el emulador. Sirve de referencia, no se copia (`CLAUDE.md`: lo validado se reescribe con tests).
- `kotlin-original/`: los tests `GameEngineTest.kt` (10) y `GameProgressRepositoryTest.kt` (3) son el oráculo.

## Decisiones que el plan da por tomadas

- Término **Mundo** en código y carpetas: `WorldData`, `mundos/<id>/`. Nunca "escenario" ni "bioma".
- **El Avance llega al 100 % al cruzar la Meta**: `advance = clamp(x / (x de la Meta − ancho del Orco), 0, 1)`.
- **Preselección**: el siguiente Nivel **Disponible** sin superar; el 1 si no hay ninguno Superado; el último si están todos Superados.
- El resto de `docs/paridad.md`: Cuenta atrás de 1,5 s tras morir, Pausa, Game Over con panel, Avisos una vez por Partida, sin salto en el aire tras caer sin saltar, "ha superado", splash con carga real, Atrás según la regla 14.
- Coordenadas de Kotlin con la Y hacia arriba en datos, lógica y tests. Solo `WorldSpace.to_view()` invierte la Y (ADR 0003).
- Valores de movimiento validados en el prototipo: 390 / −3.400 / 960 / 880, sin cambios.

## Cómo se ejecuta

- **Un hito por rama**: `git checkout -b migracion/H1-datos` (o `H2-motor`, `H3-niveles`, `H4-dibujo`, `H5-pantallas`, `H6-theme`, `H7-paridad`).
- **Cada tarea con TDD** (`superpowers:test-driven-development`): escribir el test, verlo **fallar** con el comando de la tarea, implementar lo mínimo, verlo **pasar**, pasar la suite completa y hacer commit.
- **Comandos** (desde la raíz, en Bash):
  - Un archivo: `tools/run-tests.sh -gselect=<archivo_de_test>.gd`
  - Todo: `tools/run-tests.sh`
  - APK: `tools/export-apk-debug.sh` y luego `adb install -r build/crazy-orcs-debug.apk`
- **Commit por tarea**, con el mensaje que indica cada una, más la línea `Co-Authored-By`. Push solo cuando el usuario lo pida.
- **Cierra el editor de Godot** antes de que Claude edite `.tscn`, `.tres` o `project.godot`.
- **Ayudantes de test** (no empiezan por `test_`, así que GUT no los ejecuta):
  - `tests/helpers/level_factory.gd` (`class_name LevelFactory`): construye `LevelData` en código, para los niveles de prueba de los tests de Kotlin.
  - `tests/helpers/config_factory.gd`: un `GameConfig` con valores cambiados (`maxLives = 1`, etc.).
  - `tests/helpers/autopilot.gd`: el piloto automático de `allSevenLevels_areFullyPlayable…`.
- **Guardado en tests**: los tests que tocan disco usan `user://tests/` y lo borran en `after_each`. Nunca tocan `user://save.json`.

---

## H1. Datos y guardado

**Se comprueba con:** `tools/run-tests.sh` en verde. El catálogo, con 2 Mundos, 7 Niveles (todavía sin geometría), 4 Modelos y 6 Pieles, se abre en el inspector. El Progreso se guarda y se recupera tras cerrar.

### T1.1 Clases de datos

- **Archivos:** `scripts/resources/game_config.gd`, `skin_data.gd`, `orc_model_data.gd`, `terrain_segment_data.gd`, `obstacle_data.gd`, `pit_data.gd`, `ceiling_data.gd`, `tutorial_trigger_data.gd`, `level_data.gd`, `world_data.gd`, `game_catalog.gd`. Test: `tests/unit/test_resources.gd`.
- **Test primero:**
  - `test_game_config_defaults_match_kotlin`: orco 44 × 52, `run_speed` 390, `gravity` −3400, saltos 960 y 880, `max_jumps` 2, `max_lives` 5, `death_duration` 0,72, `countdown_duration` 1,5, Meta 36 × 150 y `max_step_delta` 0,05.
  - `test_pit_defaults`: `depth` 54, `spike_height` 26.
  - `test_level_data_starts_empty`: las listas tipadas empiezan vacías.
- **Implementación:** campos `@export` con tipo estático, tal como en `docs/arquitectura.md` §4, sin métodos con reglas. `ObstacleData.visual` es un enum con `CUT_LOG`, `MOSSY_STONE`, `CAVE_BOULDER` y `STALAGMITE`.
- **Verificación:** `tools/run-tests.sh -gselect=test_resources.gd`
- **Commit:** `H1: clases Resource de datos`

### T1.2 Catálogo, Pieles, Modelos, Mundos y Niveles (metadatos)

- **Archivos:**
  - `data/game_config.tres`
  - `data/pieles/{verde_clasico,marron_tierra,cobrizo,ceniza_oscura,acido_toxico,carmesi}.tres`
  - `data/orcos/{grimjaw,kragor,drekthar,vorgath}.tres`
  - `mundos/tierras_toxicas/mundo.tres` y `niveles/nivel_01..04.tres`
  - `mundos/cuevas/mundo.tres` y `niveles/nivel_01..03.tres`
  - `data/catalogo.tres`
  - Test: `tests/unit/test_catalog.gd`
- **Test primero:**
  - `test_two_worlds_in_order`: los ids son `tierras_toxicas` y `cuevas`, en ese orden, con sus nombres y subtítulos de `BiomeId` ("4 niveles • Ruinas ácidas…").
  - `test_level_counts_and_numbers`: 4 y 3 Niveles numerados 1..n, con `short_label`, `display_name` y `subtitle` de `LevelId`.
  - `test_skins`: 6 Pieles con nombre y colores base, sombra y brillo de `OrcSkinColor`.
  - `test_models`: 4 Modelos con nombre, título, descripción, pintura y ojos de `OrcModel`. Pieles por defecto: Grimjaw → verde_clasico, Kragor → ceniza_oscura, Drek'thar → marron_tierra, Vorgath → cobrizo.
  - `test_default_model_is_grimjaw`.
  - `test_ids_unique`.
- **Implementación:** cada `LevelData` lleva sus metadatos, `total_length` y `finish` según la tabla de Niveles de `docs/paridad.md`. Los Tramos, Obstáculos, Fosos, Techos y Avisos quedan vacíos hasta H2 (Tierras Tóxicas 1) y H3 (el resto).
- **Verificación:** `tools/run-tests.sh -gselect=test_catalog.gd`
- **Commit:** `H1: catálogo con 2 Mundos, 7 Niveles, 4 Modelos y 6 Pieles`

### T1.3 Reglas del Progreso (`PlayerProgress`)

- **Archivos:** `scripts/core/player_progress.gd`. Test: `tests/unit/test_player_progress.gd`.
- **Test primero.** Los tres portados de `GameProgressRepositoryTest`:
  - `test_initial_progress_unlocks_only_level_1_and_preselects_it`: en ambos Mundos, solo el 1 está Disponible y es la Preselección.
  - `test_completing_levels_unlocks_sequentially`: superar Tierras Tóxicas 1 desbloquea el 2 y no el 3, y no afecta a Cuevas. Con la regla nueva, **la Preselección pasa a ser el 2** (Kotlin decía el 1). Tras superar el 2, es el 3; tras el 3, el 4.
  - `test_skin_persists_per_model` (la persistencia se prueba en T1.4): Kragor con Carmesí y Grimjaw con Cobrizo; el Guerrero activo es Grimjaw con Cobrizo; al elegir Kragor vuelve su Carmesí.

  Los nuevos:
  - `test_preselects_last_level_when_world_complete`: con los 4 Superados, la Preselección es el 4.
  - `test_mark_completed_returns_false_when_already_completed` (regla 8): superar otra vez el 1 con el 3 Superado no cambia nada.
  - `test_level_state_values`: LOCKED, AVAILABLE y COMPLETED.
  - `test_set_active_skin_only_changes_active_model` (regla 10).
- **Implementación:** la interfaz de `docs/arquitectura.md` §5.2. Recibe el `GameCatalog` y los tests usan el catálogo real.
- **Verificación:** `tools/run-tests.sh -gselect=test_player_progress.gd`
- **Commit:** `H1: reglas de Progreso, desbloqueo y Preselección`

### T1.4 Formato del guardado (`SaveCodec`)

- **Archivos:** `scripts/core/save_codec.gd`, `tests/fixtures/saves/v1.json` (elimina el `.gitkeep`). Test: `tests/unit/test_save_codec.gd`.
- **Test primero:**
  - `test_round_trip`: `decode(encode(p))` conserva el Guerrero activo, la Piel de cada Modelo y el Nivel más alto Superado por Mundo. Cubre la parte de persistencia de `skinCustomization_persistsIndependentlyPerOrcModel` y de la recarga de `completingLevels_…`.
  - `test_encode_has_save_version_1`.
  - `test_decode_fixture_v1`: el fixture produce el Progreso esperado.
  - `test_decode_tolerates_invalid_values`: un modelo o una piel desconocidos vuelven al valor por defecto; un Nivel superado de 99 se queda en 4 y uno de −3, en 0.
  - `test_decode_empty_or_newer_version_gives_empty_progress`: `{}`, un valor que no es diccionario y `save_version` 2 devuelven un Progreso vacío, sin error.
- **Implementación:** ADR 0008. JSON con `save_version`, `active_model`, `skins` y `highest_completed`. Las migraciones van encadenadas, aunque por ahora no hay ninguna.
- **Verificación:** `tools/run-tests.sh -gselect=test_save_codec.gd`
- **Commit:** `H1: SaveCodec con save_version 1 y fixture`

### T1.5 Autoload `SaveManager`

- **Archivos:** `scripts/autoload/save_manager.gd`, `project.godot` (`[autoload]`, el primero). Test: `tests/unit/test_save_manager.gd`.
- **Test primero** (con `save_path = "user://tests/save.json"`):
  - `test_load_missing_returns_empty`.
  - `test_save_then_load`.
  - `test_corrupt_json_returns_empty`.
  - `test_save_is_atomic`: escribe en `.tmp` y renombra; no queda ningún `.tmp` al terminar.
- **Verificación:** `tools/run-tests.sh -gselect=test_save_manager.gd`
- **Commit:** `H1: autoload SaveManager`

### T1.6 Autoload `GameState`

- **Archivos:** `scripts/autoload/game_state.gd`, `project.godot` (detrás de `SaveManager`). Test: `tests/unit/test_game_state.gd`.
- **Test primero** (usando `SaveManager` con la ruta de tests y `GameState.reload()`):
  - `test_loads_catalog`.
  - `test_select_model_saves_and_emits_progress_changed`.
  - `test_complete_level_persists_across_reload`.
  - `test_complete_level_twice_emits_once` (regla 8).
- **Implementación:** `docs/arquitectura.md` §6.
- **Verificación:** `tools/run-tests.sh`, con la suite completa en verde.
- **Commit:** `H1: autoload GameState con guardado tras cada cambio`

---

## H2. Motor de juego y Partida jugable

**Se comprueba con:** la suite en verde y `game.tscn` como escena principal. Tierras Tóxicas 1, dibujado con formas simples, se juega en el emulador: Start, saltos, Avisos, Muerte con Cuenta atrás, Meta y Nivel guardado como Superado.

Todo el código de `scripts/core/` empieza con el comentario `# Coordenadas de mundo: Y hacia arriba (ADR 0003).`

### T2.1 `WorldSpace`

- **Archivos:** `scripts/render/world_space.gd`. Test: `tests/unit/test_world_space.gd`.
- **Test primero:**
  - `test_to_view_inverts_y`: `(10, 52)` pasa a `(10, −52)`.
  - `test_rect_to_view`: un rectángulo de mundo apoyado en `y` (base) y con altura `h` queda con la esquina superior izquierda en `(x, −(y + h))`.
- **Verificación:** `tools/run-tests.sh -gselect=test_world_space.gd`
- **Commit:** `H2: WorldSpace, única conversión mundo→vista`

### T2.2 `TerrainProfile`

- **Archivos:** `scripts/core/terrain_profile.gd`. Test: `tests/unit/test_terrain_profile.gd`.
- **Test primero:**
  - `test_ground_height_flat_and_slope`: interpola en Cuestas.
  - `test_ground_before_first_and_after_last_segment`.
  - `test_is_slope_threshold_0_5`.
  - `test_step_wall_hit_when_step_above_10`.
  - `test_no_step_wall_when_10_or_less`.
  - `test_no_step_wall_if_orc_above_step_top_minus_9`.
- **Verificación:** `tools/run-tests.sh -gselect=test_terrain_profile.gd`
- **Commit:** `H2: perfil de Terreno y paredes de Escalón`

### T2.3 `HazardCheck`

- **Archivos:** `scripts/core/hazard_check.gd`. Test: `tests/unit/test_hazard_check.gd`.
- **Test primero:**
  - Obstáculo: `test_obstacle_overlap_with_insets`, con márgenes de 6 u (Orco) y 3 u (Obstáculo).
  - `test_obstacle_top_also_kills`: no se puede pisar.
  - Foso: `test_over_pit_uses_center_with_4_margin` y `test_spikes_kill_below_minus_28`.
  - Techo: `test_ceiling_kills_when_head_reaches_tip`, con márgenes de 6 u.
  - `test_returns_hazard_kind`.
- **Verificación:** `tools/run-tests.sh -gselect=test_hazard_check.gd`
- **Commit:** `H2: detección de Peligros`

### T2.4 `OrcPhysics`

- **Archivos:** `scripts/core/orc_physics.gd`, `scripts/core/orc_state.gd`. Test: `tests/unit/test_orc_physics.gd`.
- **Test primero:**
  - `test_gravity_and_landing_tolerance_9`.
  - `test_follows_slopes_up_and_down` (la primera parte de `multilevelTerrain_…`).
  - `test_ground_jump_960_then_double_880`.
  - `test_no_third_jump`.
  - `test_landing_resets_jumps`.
  - `test_no_air_jump_after_walking_off_edge`: **regla nueva**. Al caer de una Caída o meterse en un Foso sin haber saltado, `jump()` no hace nada.
- **Verificación:** `tools/run-tests.sh -gselect=test_orc_physics.gd`
- **Commit:** `H2: física del Orco con la regla del primer salto`

### T2.5 `RunSimulation`: fases, Muerte, Vidas y Cuenta atrás

- **Archivos:** `scripts/core/run_simulation.gd`, `scripts/core/run_event.gd`. Test: `tests/unit/test_run_simulation.gd`.
- **Test primero.** Portados con `step(1.0/60.0)` (u otro `delta` donde Kotlin lo usa) y `LevelFactory`:
  - `test_slopes_auto_and_crash_into_unjumped_step` y `test_jump_before_step_reaches_finish` (`multilevelTerrain_…`).
  - `test_giant_obstacle_needs_double_jump` (`toxicLevel4GiantObstacles_…`).
  - `test_drop_under_low_ceiling_survives_but_jump_dies` (`caveLevel3DropOff_…`).
  - `test_falling_into_pit_dies` (`fallingIntoSpikePit_…`).
  - `test_low_ceiling_single_ok_double_dies` (`caveOppressiveLowCeiling_…`).
  - `test_losing_last_life_game_over` (`losingLastLife_…`). En vez de `reset()`, un `RunSimulation` nuevo empieza en READY con todas las Vidas.

  Los nuevos:
  - `test_death_knockback_480_or_minus_160_on_ceiling`.
  - `test_respawn_goes_to_countdown_then_playing_after_1_5s`.
  - `test_ignores_jump_outside_playing`.
  - `test_step_clamps_delta_to_0_05`.
  - `test_events_emitted` (`DIED`, `RESPAWNED`, `COUNTDOWN_FINISHED`, `GAME_OVER`).
- **Verificación:** `tools/run-tests.sh -gselect=test_run_simulation.gd`
- **Commit:** `H2: RunSimulation con Muerte, Vidas y Cuenta atrás`

### T2.6 `RunSimulation`: Meta, Avance y Pausa

- **Archivos:** `scripts/core/run_simulation.gd`. Test: `tests/unit/test_run_simulation_finish_pause.gd`.
- **Test primero:**
  - `test_reaching_finish_stops_and_marks_finished` (`reachingFinishLine_…`): `vx` 0 y el Orco pegado a la Meta.
  - `test_advance_reaches_100_at_finish`: **mejora**. Avance 1,0 en FINISHED y 0 en la salida.
  - `test_death_wins_over_finish_same_frame`.
  - `test_pause_from_playing_countdown_and_tutorial_and_resume_returns`.
  - `test_paused_step_changes_nothing`.
- **Verificación:** `tools/run-tests.sh -gselect=test_run_simulation_finish_pause.gd`
- **Commit:** `H2: Meta, Avance al 100 % y Pausa`

### T2.7 Geometría de Tierras Tóxicas 1 y Avisos de tutorial

- **Archivos:** `mundos/tierras_toxicas/niveles/nivel_01.tres`, con los datos de `createToxicLevel1` y las coordenadas tal cual. `tests/helpers/autopilot.gd`. Tests: `tests/unit/test_tutorial.gd`, `tests/unit/test_level_toxic_1.gd`.
- **Test primero:**
  - `test_tutorial_pauses_with_runway` (`tutorialTrigger_…`): pausa antes de 200 pasos, más de 300 u hasta el tronco, nada se mueve en pausa y tras `dismiss_tutorial` avanza más de 200 u en 36 pasos sin morir.
  - `test_each_tutorial_shows_once_per_run_even_after_death`: **mejora**.
  - `test_new_run_shows_tutorials_again`.
  - `test_toxic_1_structure`: la parte de Tierras Tóxicas 1 de `allSevenLevels_haveExpectedStructure…`. 2 Obstáculos, Foso corto y largo, 4 Avisos con 380 u o más de antelación y Escalón de más de 10 u.
  - `test_toxic_1_completable_without_damage`: con el piloto automático de Kotlin, cerrando los Avisos.
- **Verificación:** `tools/run-tests.sh -gselect=test_tutorial.gd` y luego `-gselect=test_level_toxic_1.gd`
- **Commit:** `H2: Tierras Tóxicas 1 y Avisos una vez por Partida`

### T2.8 Mapa de entradas

- **Archivos:** `project.godot` (`[input]`). Test: `tests/unit/test_input_map.gd`.
- **Test primero:** `test_actions_exist`: `jump` con la barra espaciadora y `ability` sin teclas (reservada para la Habilidad extra).
- **Verificación:** `tools/run-tests.sh -gselect=test_input_map.gd`
- **Commit:** `H2: acciones jump y ability`

### T2.9 Escena de Partida con formas simples

- **Archivos:**
  - Escenas: `scenes/game/game.tscn`, `scenes/game/level.tscn`, `scenes/player/orc.tscn`.
  - Scripts: `scripts/game/game_session.gd`, `level_view.gd`, `orc_view.gd`, `camera_rig.gd`, `touch_zones.gd`.
  - Tests: `tests/scenes/test_game_session.gd`, `tests/unit/test_camera_rig.gd`.
- **Test primero:**
  - `test_camera_center_formula`: con 1280 × 720 y zoom 1,2, el Orco queda al 17 % del ancho y el suelo de cámara al 81 % del alto (`docs/arquitectura.md` §3).
  - `test_camera_y_smoothing_0_68`.
  - `test_session_defaults_to_toxic_1_without_params`.
  - `test_finished_event_marks_level_in_game_state`.
  - `test_touch_right_half_jumps_left_half_does_not`.
  - `test_handle_back_pauses_in_playing` (la lógica; el router llega en H5).
- **Implementación:** `LevelView` y `OrcView` con la interfaz definitiva (`show_level`, `follow`, `show_avatar`, `update_pose`), pero dibujando rectángulos como el prototipo. La física va en `_physics_process`. Mientras no haya overlays (H5), un `Label` provisional muestra la fase y tocar la pantalla en READY llama a `start()`.
- **Verificación:** `tools/run-tests.sh`, y además `tools/export-apk-debug.sh` e instalarlo en el emulador para jugar Tierras Tóxicas 1 hasta la Meta.
- **Commit:** `H2: game.tscn jugable con formas simples`

### T2.10 Escena principal

- **Archivos:** `project.godot` (`run/main_scene` → `res://scenes/game/game.tscn`).
- **Verificación:** `tools/run-tests.sh` y una prueba en el emulador. El prototipo sigue en `prototypes/` hasta H7.
- **Commit:** `H2: game.tscn como escena principal`

---

## H3. Los 7 Niveles

**Se comprueba con:** la suite en verde. Cada Nivel carga desde su `.tres`, tiene la estructura de `docs/paridad.md` y el piloto automático lo completa sin perder Vidas.

Las tareas T3.1 a T3.6 son independientes y admiten `superpowers:subagent-driven-development` (un subagente por Nivel). Todas siguen el mismo patrón:

- **Archivos:** `mundos/<mundo>/niveles/nivel_NN.tres`, con los datos de la función `create…` de `LevelGenerator.kt` copiados tal cual (Y hacia arriba). Test: `tests/unit/test_level_<mundo>_<n>.gd`.
- **Test primero:**
  - `test_structure`: longitud, Meta, número de Obstáculos, Fosos cortos y largos, Techos y Tramos según la tabla de Niveles de `docs/paridad.md`.
  - `test_completable_without_damage`: con `tests/helpers/autopilot.gd`.
- **Verificación:** `tools/run-tests.sh -gselect=test_level_<mundo>_<n>.gd`
- **Commit:** `H3: <Mundo> <n> (<nombre>)`

| Tarea | Nivel | Función de Kotlin |
| --- | --- | --- |
| T3.1 | Tierras Tóxicas 2 (Estándar) | `createToxicLevel2` |
| T3.2 | Tierras Tóxicas 3 (Extremo) | `createToxicLevel3` |
| T3.3 | Tierras Tóxicas 4 (Colosos) | `createToxicLevel4` |
| T3.4 | Cuevas 1 (Galerías) | `createCaveLevel1` |
| T3.5 | Cuevas 2 (Abismo) | `createCaveLevel2` |
| T3.6 | Cuevas 3 (Sima Profunda) | `createCaveLevel3` |

### T3.7 Validación del catálogo completo

- **Archivos:** test `tests/unit/test_all_levels.gd`.
- **Test primero:**
  - `test_cross_level_structure`: el resto de `allSevenLevels_haveExpectedStructure…`. Tierras Tóxicas 1 es más corto que la 2; la 3 tiene Cuestas; la 2 mezcla tronco y piedra; la 4 tiene 3 o más Obstáculos al menos un 50 % más altos que el máximo de la 2; Cuevas 1 tiene Techos y estalagmita y roca; el techo más bajo de Cuevas 2 está por debajo del de Cuevas 1; Cuevas 3 tiene Cuestas y una Caída de 100 u o más.
  - `test_every_level_completable`: `allSevenLevels_areFullyPlayable…` recorriendo el catálogo.
  - `test_levels_are_well_formed`: Tramos contiguos que cubren hasta `total_length` + 400, Meta dentro de la longitud, ids de Avisos únicos.
- **Verificación:** `tools/run-tests.sh`
- **Commit:** `H3: validación de los 7 Niveles`

---

## H4. Dibujo portado de `GameRenderer.kt`

**Se comprueba con:** la suite en verde y capturas del emulador de los 7 Niveles y los 4 Modelos con 2 Pieles distintas, puestas al lado de las de Kotlin. Para capturar: `adb exec-out screencap -p > captura.png`.

Norma común: los painters (`scripts/render/*_painter.gd`) son funciones estáticas que dibujan sobre un `CanvasItem` en espacio de vista. Lo que tiene lógica (colores, recorte, poses) sale a funciones puras con test. El dibujo en sí se comprueba con un *smoke test*, que lo dibuja en headless sin errores, y con capturas.

### T4.1 Paleta del mundo

- **Archivos:** `scripts/render/palette.gd`, desde `CrazyOrcPalette.kt` y los colores de juego de `Color.kt`. Test: `tests/unit/test_palette.gd`.
- **Test primero:** `test_palette_matches_kotlin_hex`, para cada constante.
- **Verificación:** `tools/run-tests.sh -gselect=test_palette.gd`
- **Commit:** `H4: paleta del mundo`

### T4.2 Fondos de cada Mundo

- **Archivos:** `scripts/render/backdrop_painter.gd`, nodo de fondo en `level.tscn` con parallax. Test: `tests/scenes/test_level_view_draw.gd` (smoke).
- **Test primero:** `test_backdrop_draws_for_each_world`.
- **Implementación:** cielo, luna y parallax de Tierras Tóxicas, y fondo de cueva, de `drawBackground` y sus funciones auxiliares en `GameRenderer.kt`.
- **Verificación:** test y captura.
- **Commit:** `H4: fondos de Tierras Tóxicas y Cuevas`

### T4.3 Terreno, Escalones y Fosos

- **Archivos:** `scripts/render/terrain_painter.gd`, `level_view.gd` (con recorte por rango visible). Tests: `tests/unit/test_level_view_culling.gd`, smoke.
- **Test primero:** `test_visible_range_only_includes_items_in_view`.
- **Implementación:** costra, paredes de Escalón y Fosos con pinchos.
- **Verificación:** tests y captura de Tierras Tóxicas 3.
- **Commit:** `H4: Terreno, Escalones y Fosos`

### T4.4 Techos con estalactitas

- **Archivos:** `scripts/render/ceiling_painter.gd`.
- **Verificación:** smoke test y captura de Cuevas 2.
- **Commit:** `H4: Techos`

### T4.5 Obstáculos

- **Archivos:** `scripts/render/obstacle_painter.gd`.
- **Test primero:** `test_draws_each_visual` (smoke de los 4 visuales).
- **Verificación:** test y captura de Tierras Tóxicas 4 y Cuevas 1.
- **Commit:** `H4: tronco, piedra, roca y estalagmita`

### T4.6 Meta

- **Archivos:** `scripts/render/finish_painter.gd`.
- **Verificación:** smoke test y captura.
- **Commit:** `H4: Meta`

### T4.7 Orcos

- **Archivos:** `scripts/render/orc_painter.gd`. Tests: `tests/unit/test_orc_colors.gd`, smoke.
- **Test primero:**
  - `test_orc_colors_from_model_and_skin`: piel base, sombra y brillo de `SkinData`; pintura y ojos de `OrcModelData`.
  - `test_draws_each_model`.
  - `test_head_icon_draws`.
- **Implementación:** los 4 Modelos con su equipo (hombrera, parche, cuernos, yelmo) y la cabeza para las Vidas.
- **Verificación:** tests y captura de los 4 Modelos.
- **Commit:** `H4: 4 Modelos de Orco con su Piel`

### T4.8 `OrcView`: poses y animación

- **Archivos:** `scripts/game/orc_view.gd`. Test: `tests/unit/test_orc_pose.gd`.
- **Test primero:** `test_pose_from_state`: correr con `anim_time`, saltar y morir con `death_progress`, de una función pura `pose_for(orc, phase, death_progress)`.
- **Verificación:** test y prueba en el emulador.
- **Commit:** `H4: poses del Orco`

### T4.9 Indicador de toque

- **Archivos:** `scripts/game/tap_feedback.gd`. Test: `tests/unit/test_tap_feedback.gd`.
- **Test primero:** `test_ring_scale_and_alpha_curves`: escala de 0,82 a 1,25 en 220 ms y desvanecido en 680 ms.
- **Verificación:** test y prueba en el emulador.
- **Commit:** `H4: indicador de toque`

---

## H5. Pantallas, navegación y botón Atrás

**Se comprueba con:** la suite en verde. En el emulador se recorre todo: splash → menú → Avatar → selector → Partida → Siguiente nivel, Reintentar, Niveles, Pausa y Game Over, con Atrás en cada pantalla según la regla 14.

Las pantallas solo usan `ui/theme.tres`: nada de `theme_override_*`. El test de H6 lo vigilará.

### T5.1 Autoload `SceneRouter`

- **Archivos:** `scripts/autoload/scene_router.gd`, `project.godot` (el tercer autoload). Test: `tests/scenes/test_scene_router.gd`, con pantallas de prueba en `tests/helpers/`.
- **Test primero:**
  - `test_go_to_back_replace_reset_to`.
  - `test_setup_called_with_params_before_ready`.
  - `test_back_asks_screen_first`: si `handle_back()` devuelve `true`, no saca la pantalla de la pila.
  - `test_back_at_root_quits`: la salida se inyecta como `Callable` para poder probarla.
  - `test_wm_go_back_request_triggers_back`.
- **Verificación:** `tools/run-tests.sh -gselect=test_scene_router.gd`
- **Commit:** `H5: SceneRouter con pila y botón Atrás`

### T5.2 Splash

- **Archivos:** `scenes/ui/splash.tscn`, `scripts/ui/splash.gd`, `assets/co_vert.jpg` (copiado de Kotlin). `project.godot` (`run/main_scene` → splash). Test: `tests/scenes/test_splash.gd`.
- **Test primero:**
  - `test_goes_to_main_menu_after_load_and_min_time`, con el mínimo configurable para el test.
  - `test_progress_bar_reflects_loader`.
- **Verificación:** test y arranque en el emulador.
- **Commit:** `H5: splash con carga real`

### T5.3 Menú principal

- **Archivos:** `scenes/ui/main_menu.tscn`, `scripts/ui/main_menu.gd`. Test: `tests/scenes/test_main_menu.gd`.
- **Test primero:**
  - `test_shows_active_warrior`: nombre, título y "Piel: …".
  - `test_world_cards_show_progress`: "Progreso: n / total niveles".
  - `test_world_card_opens_level_selector`.
  - `test_avatar_button_opens_selection`.
- **Verificación:** `tools/run-tests.sh -gselect=test_main_menu.gd`
- **Commit:** `H5: menú principal`

### T5.4 Selección de Avatar

- **Archivos:** `scenes/ui/avatar_selection.tscn`, `scripts/ui/avatar_selection.gd`, con `OrcView` estático. Test: `tests/scenes/test_avatar_selection.gd`.
- **Test primero:**
  - `test_select_model_updates_game_state`.
  - `test_skin_header_uses_model_name`: "2. COLOR DE PIEL DE {MODELO}".
  - `test_select_skin_for_active_model`.
- **Verificación:** `tools/run-tests.sh -gselect=test_avatar_selection.gd`
- **Commit:** `H5: selección de Avatar`

### T5.5 Selector de niveles

- **Archivos:** `scenes/ui/level_selector.tscn`, `scripts/ui/level_selector.gd`. Test: `tests/scenes/test_level_selector.gd`.
- **Test primero:**
  - `test_states_and_texts`: BLOQUEADO con "X" y "Supera el Nivel n−1 para desbloquear", DISPONIBLE, SUPERADO, y la cabecera "Superados: n/total • Selecciona nivel".
  - `test_preselects_next_available_or_last` (decisión tomada).
  - `test_tap_only_selects`.
  - `test_start_goes_to_game_with_world_and_number`.
- **Verificación:** `tools/run-tests.sh -gselect=test_level_selector.gd`
- **Commit:** `H5: selector de niveles con la Preselección nueva`

### T5.6 HUD

- **Archivos:** `scenes/ui/hud.tscn`, `scripts/ui/hud.gd`. Test: `tests/scenes/test_hud.gd`.
- **Test primero:**
  - `test_lives_heads_count`.
  - `test_label_world_level_and_meta_percent`: "{Mundo} • Nivel n • META: X%".
  - `test_meta_shows_100_at_finish`.
  - `test_pause_button_emits`.
- **Verificación:** `tools/run-tests.sh -gselect=test_hud.gd`
- **Commit:** `H5: HUD con Pausa, Vidas y Avance`

### T5.7 Overlays

- **Archivos:** `scenes/ui/overlays/{ready_panel,countdown,pause_panel,tutorial_panel,finished_panel,game_over_panel}.tscn` y sus scripts. Test: `tests/scenes/test_overlays.gd`.
- **Test primero:**
  - `test_ready_texts_and_start_signal`.
  - `test_countdown_shows_3_2_1`.
  - `test_pause_buttons_emit_resume_retry_levels_menu`.
  - `test_tutorial_panel_title_message_and_tap_to_continue`.
  - `test_finished_text_ha_superado`.
  - `test_finished_next_only_if_exists`.
  - `test_game_over_retry_and_levels`.
- **Verificación:** `tools/run-tests.sh -gselect=test_overlays.gd`
- **Commit:** `H5: overlays de Partida`

### T5.8 Conectar la Partida

- **Archivos:** `scenes/game/game.tscn`, `scripts/game/game_session.gd` (quita el `Label` provisional de T2.9). Test: `tests/scenes/test_game_flow.gd`.
- **Test primero:**
  - `test_back_by_phase`: regla 14. En PLAYING, COUNTDOWN o TUTORIAL_PAUSED abre la Pausa; en PAUSED, continúa; en READY, FINISHED o GAME_OVER vuelve al selector.
  - `test_retry_creates_new_run_with_full_lives`.
  - `test_next_level_replaces_game`.
  - `test_menu_resets_to_main_menu`.
  - `test_game_over_shows_panel_not_menu`.
- **Verificación:** `tools/run-tests.sh`, y en el emulador el recorrido completo con Atrás.
- **Commit:** `H5: Partida conectada con overlays y router`

### T5.9 Área segura y zonas táctiles

- **Archivos:** `scripts/game/touch_zones.gd`, `hud.gd`. Test: `tests/scenes/test_safe_area.gd`.
- **Test primero:**
  - `test_buttons_at_least_48dp`.
  - `test_hud_inside_safe_area`, con un área segura simulada.
- **Verificación:** test y emulador con muesca (perfil con *display cutout*).
- **Commit:** `H5: área segura y botones de 48 dp`

---

## H6. Theme

**Se comprueba con:** la suite en verde, ninguna escena con estilos sueltos y capturas de todas las pantallas coherentes con Kotlin.

### T6.1 `ui/theme.tres` desde Kotlin

- **Archivos:** `ui/theme.tres`, `ui/DESIGN.md`, `assets/fonts/` (si `Type.kt` usa fuentes propias). Test: `tests/unit/test_theme.gd`.
- **Test primero:**
  - `test_theme_has_variations`: `PanelDark`, `PanelCard`, `TitleLabel`, `GoldButton`, `ActionButton`, `OutlineButton`…
  - `test_colors_match_kotlin_palette`.
- **Implementación:** colores de `Color.kt` y `CrazyOrcPalette.kt`, tamaños de `Type.kt` y estilos de botones y paneles de las pantallas de Kotlin (bordes dorados, esquinas de 10 a 20 dp). `ui/DESIGN.md` documenta cada color y su papel.
- **Verificación:** `tools/run-tests.sh -gselect=test_theme.gd`
- **Commit:** `H6: theme.tres y DESIGN.md desde la paleta de Kotlin`

### T6.2 Ningún estilo suelto

- **Archivos:** test `tests/unit/test_no_style_overrides.gd`, y las escenas de `scenes/ui/` y `scenes/game/` que haga falta ajustar.
- **Test primero:** `test_no_theme_overrides_in_scenes`. Recorre los `.tscn` (salvo `prototypes/` y `addons/`) y falla si encuentra `theme_override_`.
- **Verificación:** `tools/run-tests.sh` y capturas de todas las pantallas en el emulador.
- **Commit:** `H6: pantallas solo con theme.tres`

---

## H7. Paridad final

**Se comprueba con:** todas las filas de `docs/paridad.md` con la columna "Comprobado" rellena (test, a mano o falta, y nada en "falta") y el juego probado en el emulador y en un móvil real.

### T7.1 Recorrido de la paridad

- **Archivos:** `docs/paridad.md`.
- **Acción:** `superpowers:verification-before-completion`. Para cada fila, anotar el test que la cubre o "a mano (emulador/móvil)". Lo que falte se convierte en una tarea nueva antes de seguir.
- **Verificación:** `tools/run-tests.sh` y `tools/export-apk-debug.sh` en verde.
- **Commit:** `H7: paridad comprobada`

### T7.2 Prueba en el móvil real

- **Acción (usuario):** instalar el APK y jugar los 7 Niveles. Confirmar el tacto del salto (pendiente desde el paso 5) y Atrás en cada pantalla.
- **Archivos:** `docs/paridad.md` ("Valores validados": confirmar o ajustar `data/game_config.tres`).
- **Commit:** `H7: valores confirmados en móvil`

### T7.3 Limpieza

- **Archivos:** borrar `prototypes/movimiento/` y `scenes/main.tscn` (la escena principal ya es el splash). Revisar que `project.godot` no apunte a ninguno.
- **Verificación:** `tools/run-tests.sh` y exportación.
- **Commit:** `H7: retira el prototipo`
- **Después** (paso 9 de `docs/migracion-kotlin.md`): etiqueta `kotlin-final` y `git rm -r kotlin-original` en una rama propia.
