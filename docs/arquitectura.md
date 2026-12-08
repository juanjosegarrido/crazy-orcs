# Arquitectura de Crazy Orcs en Godot

Diseño del juego migrado desde `kotlin-original/`. Parte de `CONTEXT.md` (vocabulario y reglas), `docs/paridad.md` (qué se conserva, mejora o descarta) y `CLAUDE.md` (normas del proyecto). Las decisiones importantes tienen su ADR en `docs/adr/` (0003 a 0008).

Todavía no hay código. Los nombres de clases, señales y métodos son la propuesta que seguirá el plan del paso 6.

## 1. Idea general

```
            datos (.tres)                    lógica pura (RefCounted)             presentación (nodos)
┌──────────────────────────────┐   ┌──────────────────────────────────┐   ┌──────────────────────────────┐
│ GameCatalog                  │   │ RunSimulation  ← una Partida     │   │ game.tscn (GameSession)      │
│  ├ WorldData ─ LevelData[]   │──▶│ PlayerProgress ← el Progreso     │◀──│  ├ LevelView, OrcView, cámara│
│  ├ OrcModelData[]            │   │ SaveCodec      ← formato guardado│   │  └ HUD y overlays            │
│  ├ SkinData[]                │   └──────────────────────────────────┘   │ menús (splash, menú, …)      │
│  └ GameConfig                │                  ▲                       └──────────────────────────────┘
└──────────────────────────────┘                  │                                     ▲
                                     autoloads: SaveManager · GameState · SceneRouter ──┘
```

Hay tres capas, y cada una solo conoce a las de su izquierda:

1. **Datos** (`Resource`): qué Mundos, Niveles, Modelos y Pieles hay, y las constantes de física. No tienen comportamiento.
2. **Lógica pura** (`RefCounted`, en `scripts/core/`): las reglas del juego, sin nodos, sin `SceneTree` y sin tiempo real. Todo lo que dice `CONTEXT.md` se prueba aquí con GUT en headless.
3. **Presentación** (escenas): lee el estado de la lógica, lo dibuja y le pasa la entrada del jugador. No decide nada del juego.

Los autoloads unen las capas: guardan en disco, mantienen el Progreso vivo entre pantallas y navegan.

## 2. Carpetas

```
mundos/                          Un Mundo por carpeta (antes scenarios/, ver mundos/README.md)
  tierras_toxicas/
    mundo.tres                   WorldData
    niveles/nivel_01.tres … 04   LevelData
  cuevas/
    mundo.tres
    niveles/nivel_01.tres … 03
data/
  catalogo.tres                  GameCatalog: lista de Mundos, Modelos y Pieles
  game_config.tres               GameConfig
  orcos/grimjaw.tres …           OrcModelData (4)
  pieles/verde_clasico.tres …    SkinData (6)
scripts/
  resources/                     class_name de los Resource (§4)
  core/                          lógica pura (§5)
  autoload/                      SaveManager, GameState, SceneRouter (§6)
  game/                          scripts de la escena de Partida (§7)
  render/                        dibujo por código portado de GameRenderer.kt (§8)
  ui/                            scripts de pantallas y overlays
scenes/
  game/game.tscn, level.tscn     Partida y vista del Nivel
  player/orc.tscn                vista del Orco
  ui/                            splash, main_menu, avatar_selection, level_selector, hud, overlays/
tests/unit/, tests/scenes/       GUT
tests/fixtures/saves/            guardados de ejemplo por save_version
```

`scenes/obstacles/` y `scenes/common/` desaparecen: los Obstáculos se dibujan dentro de la vista del Nivel y la cámara vive en `game.tscn`.

## 3. Coordenadas (ADR 0003)

- **Mundo**: unidades de Kotlin (u), con la **Y hacia arriba**. El suelo base está en y = 0, saltar suma y la gravedad es −3.400. Los `.tres`, `scripts/core/` y los tests usan siempre estas coordenadas, copiadas de `LevelGenerator.kt` y `GameEngineTest.kt` sin cambiar ningún signo.
- **Vista**: espacio 2D de Godot, con la Y hacia abajo y 1 u = 1 px.
- **Conversión**: hay un solo punto, `WorldSpace.to_view(p: Vector2) -> Vector2`, que devuelve `Vector2(p.x, -p.y)`, en `scripts/render/world_space.gd`. Ningún otro archivo cambia el signo de una Y. Las vistas colocan sus nodos con `to_view()` y dibujan en espacio de vista. Un test cubre la conversión y su uso en la cámara.

**Cámara** (`Camera2D` en `game.tscn`, zoom = alto del viewport / 600, que da 1,2 en 720 px). Reproduce el encuadre de Kotlin: el Orco al 17 % del ancho y el suelo de la cámara al 81 % del alto. Con `W` y `H` como tamaño del viewport, `s` como zoom, `cam_x = x del Orco` y `cam_y` como la altura de cámara (abajo), el centro de la `Camera2D` en espacio de vista es:

```
centro.x =  cam_x + (0,5 − 0,17) · W / s
centro.y = −cam_y − (0,81 − 0,5) · H / s
```

`cam_y` sigue a 0,68 × la altura del suelo bajo el Orco con suavizado `min(dt · 6, 1)`, como en Kotlin. Es presentación, así que lo calcula la cámara (`scripts/game/camera_rig.gd`), no `RunSimulation`. `W` sale del viewport real: con `expand` puede ser mayor de 1.280.

## 4. Datos (`scripts/resources/`)

| Clase | Contenido | Archivo |
| --- | --- | --- |
| `GameConfig` | Orco 44 × 52, `run_speed` 390, `gravity` −3.400, `jump_velocity` 960, `double_jump_velocity` 880, `max_jumps` 2, `max_lives` 5, `death_duration` 0,72, `countdown_duration` 1,5, Meta 36 × 150, `max_step_delta` 0,05 | `data/game_config.tres` |
| `WorldData` (antes `BiomeData`, ADR 0005) | `id` (`&"tierras_toxicas"`), `display_name`, `subtitle`, `levels: Array[LevelData]` en orden | `mundos/<id>/mundo.tres` |
| `LevelData` | `number`, `short_label`, `display_name`, `subtitle`, `total_length`, `finish: Vector2` (x, y de la Meta), `terrain: Array[TerrainSegmentData]`, `obstacles: Array[ObstacleData]`, `pits: Array[PitData]`, `ceilings: Array[CeilingData]`, `tutorial: Array[TutorialTriggerData]` | `mundos/<id>/niveles/nivel_NN.tres` |
| `TerrainSegmentData` | `start_x`, `end_x`, `start_y`, `end_y` | subrecurso de `LevelData` |
| `ObstacleData` | `x`, `y`, `width`, `height`, `visual` (enum `CUT_LOG`, `MOSSY_STONE`, `CAVE_BOULDER`, `STALAGMITE`) | subrecurso |
| `PitData` | `x`, `width`, `base_y`, `depth` (54), `spike_height` (26), `is_long` | subrecurso |
| `CeilingData` | `start_x`, `end_x`, `ceiling_y`, `stalactite_height` | subrecurso |
| `TutorialTriggerData` | `id`, `trigger_x`, `title`, `message` | subrecurso |
| `OrcModelData` | `id` (`&"grimjaw"`), `display_name`, `role_title`, `description`, `default_skin: SkinData`, `war_paint: Color`, `eye: Color` | `data/orcos/<id>.tres` |
| `SkinData` | `id` (`&"verde_clasico"`), `display_name`, `base`, `shadow`, `highlight: Color` | `data/pieles/<id>.tres` |
| `GameCatalog` | `worlds: Array[WorldData]`, `models: Array[OrcModelData]`, `skins: Array[SkinData]`, `default_model: OrcModelData`, `config: GameConfig` | `data/catalogo.tres` |

Reglas de los datos:

- **El catálogo es la única entrada**: el juego carga `data/catalogo.tres` y llega a todo lo demás por referencias. No se recorren carpetas en tiempo de ejecución, porque en un export no hay listado de directorios fiable.
- **Identificadores estables**: el guardado usa los `id` (`StringName`), nunca rutas ni índices. Un Nivel se identifica por el `id` de su Mundo y su `number`, igual que en `CONTEXT.md`.
- **Sin comportamiento**: los `Resource` no tienen métodos con reglas. Lo que en Kotlin estaba en `LevelDefinition` (`groundHeightAt`, colisiones…) pasa a `scripts/core/`.
- **Habilidad extra**: `WorldData` no tiene campo de habilidad hasta que se diseñe (`CONTEXT.md`). Cuando exista, irá en `WorldData` y `RunSimulation` la recibirá al crearse, nunca cableada en el Orco (regla 2 de `CLAUDE.md`).
- Un test recorre el catálogo y comprueba la estructura de los 7 Niveles (ids únicos, Tramos contiguos, Meta dentro de la longitud…), como `allSevenLevels_haveExpectedStructure…` de Kotlin.

## 5. Lógica pura (`scripts/core/`)

### 5.1 `RunSimulation`: la Partida (ADR 0004)

Es el módulo profundo del juego. Detrás de una interfaz pequeña lleva toda la física, las colisiones, las Vidas, la Muerte, la Cuenta atrás, la Pausa, los Avisos de tutorial y la Meta. Equivale al `GameEngine` de Kotlin, pero con las decisiones de `docs/paridad.md`.

**Interfaz**

```gdscript
class_name RunSimulation extends RefCounted

func _init(level: LevelData, config: GameConfig) -> void
# Órdenes del jugador. Cada una se ignora si la fase no la admite (no da error):
func start() -> void              # READY → PLAYING
func jump() -> void               # en PLAYING: Salto o Doble salto según las reglas
func pause() -> void              # PLAYING, COUNTDOWN o TUTORIAL_PAUSED → PAUSED
func resume() -> void             # PAUSED → la fase anterior
func dismiss_tutorial() -> void   # TUTORIAL_PAUSED → PLAYING
# Tiempo:
func step(delta: float) -> Array[RunEvent]   # avanza; delta se limita a config.max_step_delta
# Lectura (solo lectura, para vistas y tests):
var phase: Phase                  # READY, COUNTDOWN, PLAYING, PAUSED, TUTORIAL_PAUSED, DYING, GAME_OVER, FINISHED
var orc: OrcState                 # posición, velocidad, en suelo, saltos usados, saltó desde el suelo
var lives: int
var advance: float                # Avance 0..1: x / (x de la Meta − ancho del Orco)
var countdown_left: float
var death_progress: float         # 0..1
var death_cause: HazardKind       # OBSTACLE, STEP_WALL, PIT, CEILING (para el rebote y el dibujo)
var active_tutorial: TutorialTriggerData
```

"Reintentar" no está en la interfaz: crea un `RunSimulation` nuevo con el mismo `LevelData`, que es literalmente una Partida nueva.

`RunEvent` es un valor ligero con `kind` (`JUMPED`, `DOUBLE_JUMPED`, `DIED`, `RESPAWNED`, `COUNTDOWN_FINISHED`, `TUTORIAL_SHOWN`, `FINISHED`, `GAME_OVER`) y datos opcionales. Así la presentación reacciona (sonidos, overlays, guardar el Progreso) sin comparar el estado entre fotogramas.

**Lo que esconde.** Son reglas de `CONTEXT.md` que ningún llamador tiene que conocer:

- El orden de comprobación por fotograma: movimiento, Peligros, Meta y Avisos. Si hay Muerte y Meta en el mismo fotograma, gana la Muerte.
- La regla nueva del salto: sin un Salto desde el suelo no hay saltos en el aire (`orc.jumped_from_ground`).
- Tras una Muerte con Vidas, vuelve a la salida en `COUNTDOWN` y pasa sola a `PLAYING`. Sin Vidas, `GAME_OVER`.
- Los Avisos ya mostrados se recuerdan durante toda la Partida, no solo hasta la siguiente Muerte.
- Todas las tolerancias de `docs/paridad.md` (9 u de aterrizaje, 10 u de Escalón, márgenes de 4, 6 y 8 u…).

**Costuras internas.** Son módulos privados de `RunSimulation`, cada uno en su archivo y con tests propios, pero ningún llamador de fuera los usa:

| Módulo | Responsabilidad |
| --- | --- |
| `TerrainProfile` | Construido con los Tramos: `ground_height_at(x)` y `step_wall_hit(prev_y, next_x, next_y, width) -> bool` |
| `OrcPhysics` | Integra gravedad y velocidad, sigue las Cuestas, aterriza y aplica `jump()` con la regla del primer salto |
| `HazardCheck` | Dado el Orco y el `LevelData`, devuelve qué Peligro toca (o ninguno): Obstáculo, Foso, Techo o pared de Escalón |

**Tests**: se portan los 10 de `GameEngineTest` contra `RunSimulation` con `step(1.0 / 60.0)`, ajustados a las decisiones Mejorar: Avance al 100 %, Cuenta atrás en vez de READY tras morir, Avisos una vez por Partida y sin salto en el aire tras caer. Se añaden tests de lo nuevo (Pausa, Cuenta atrás). El de "los 7 niveles se completan sin daño" lleva el mismo piloto automático de Kotlin.

### 5.2 `PlayerProgress`: el Progreso

```gdscript
class_name PlayerProgress extends RefCounted

func _init(catalog: GameCatalog) -> void         # Progreso vacío: Grimjaw con su Piel por defecto, nada Superado
func level_state(world_id: StringName, number: int) -> LevelState   # LOCKED, AVAILABLE, COMPLETED
func highest_completed(world_id: StringName) -> int
func preselected_level(world_id: StringName) -> int    # regla 9 de CONTEXT.md
func mark_completed(world_id: StringName, number: int) -> bool   # true si el Progreso cambió (regla 8)
func select_model(model_id: StringName) -> void        # pasa a ser el Guerrero activo
func set_active_skin(skin_id: StringName) -> void      # Piel del Guerrero activo (regla 10)
func active_model() -> OrcModelData
func skin_for(model_id: StringName) -> SkinData
```

Recibe el catálogo para conocer cuántos Niveles tiene cada Mundo y las Pieles por defecto. Los tests construyen un catálogo pequeño en código. Se portan los 3 tests de `GameProgressRepositoryTest`, con la Preselección nueva.

### 5.3 `SaveCodec`: el formato del guardado (ADR 0008)

```gdscript
class_name SaveCodec extends RefCounted
const SAVE_VERSION := 1
static func encode(progress: PlayerProgress) -> Dictionary
static func decode(data: Dictionary, catalog: GameCatalog) -> PlayerProgress
```

- El formato v1 (JSON) guarda `save_version`, `active_model`, `skins` (modelo → piel) y `highest_completed` (mundo → número).
- `decode` aplica las migraciones de versiones anteriores en cadena y tolera valores inválidos como Kotlin: un id desconocido vuelve al valor por defecto y los números se limitan al rango del Mundo. Nunca falla: en el peor caso devuelve un Progreso vacío.
- Los tests leen `tests/fixtures/saves/v1.json`. Si cambia el formato, se sube `SAVE_VERSION`, se añade la migración y el fixture de la versión anterior (`CLAUDE.md`).

## 6. Autoloads (`scripts/autoload/`, ADR 0006)

En orden de carga:

| Autoload | Interfaz | Hace |
| --- | --- | --- |
| `SaveManager` | `load_data() -> Dictionary`, `save_data(data: Dictionary) -> void` | Lee y escribe `user://save.json`. Escribe en un temporal y lo renombra, para que un cierre a mitad no corrompa el guardado. No conoce el formato: eso es de `SaveCodec`. |
| `GameState` | `catalog`, `progress: PlayerProgress`, `select_model()`, `set_active_skin()`, `complete_level(world_id, number)`; señal `progress_changed` | Al arrancar: `SaveCodec.decode(SaveManager.load_data(), catalog)`. Tras cada cambio: guarda y emite `progress_changed`. Es lo que usan las pantallas; nadie más toca `SaveManager`. |
| `SceneRouter` | `go_to(route, params := {})`, `back()`, `replace(route, params := {})`, `reset_to(route)` | Pila de pantallas, como el `backStack` de Kotlin, y botón Atrás de Android. |

**`SceneRouter` y el botón Atrás**:
- `project.godot` lleva `application/config/quit_on_go_back=false`, para que Android no cierre la app por su cuenta.
- El router recibe `NOTIFICATION_WM_GO_BACK_REQUEST` (y la acción `ui_cancel`, para probar en escritorio) y pregunta a la pantalla actual con `handle_back() -> bool`. Si la pantalla lo resuelve (la Partida abre o cierra la Pausa, regla 14), no hace nada más. Si no, saca la pantalla de la pila y, en la raíz (menú principal), sale del juego.
- Cada pantalla recibe sus parámetros con `setup(params: Dictionary)` antes de entrar en el árbol: el selector, `world_id`; la Partida, `world_id` y `number`. El Avatar no viaja en los parámetros: la Partida lo lee de `GameState` al empezar.
- Rutas: `&"main_menu"`, `&"avatar_selection"`, `&"level_selector"`, `&"game"`. "Siguiente nivel" y "Reintentar" usan `replace(&"game", …)`. "Niveles" usa `back()` y "Menú" usa `reset_to(&"main_menu")`.
- Splash es la escena principal del proyecto. Al terminar la carga llama a `SceneRouter.reset_to(&"main_menu")` y no entra en la pila.

Los tres son los únicos autoloads. Ninguno contiene reglas del juego: las reglas están en `PlayerProgress` y `RunSimulation`.

## 7. Escenas

| Escena | Raíz y script | Qué hace |
| --- | --- | --- |
| `scenes/ui/splash.tscn` | `Control`, `scripts/ui/splash.gd` | Logo `co_vert.jpg` y barra con la carga real del catálogo (`ResourceLoader.load_threaded_*`), mínimo 1 s |
| `scenes/ui/main_menu.tscn` | `Control` | Guerrero activo, "Seleccionar Avatar" y una tarjeta por Mundo con "Progreso: n / total" |
| `scenes/ui/avatar_selection.tscn` | `Control` | Vista previa (`OrcView` en modo estático), 4 Modelos y 6 Pieles; llama a `GameState` |
| `scenes/ui/level_selector.tscn` | `Control` | Filas por Nivel con su estado y "Comenzar"; Preselección de `PlayerProgress` |
| `scenes/game/game.tscn` | `Node`, `scripts/game/game_session.gd` | La Partida (abajo) |
| `scenes/game/level.tscn` | `Node2D`, `LevelView` | Dibuja fondo, Terreno, Fosos, Techos, Obstáculos y Meta de un `LevelData` |
| `scenes/player/orc.tscn` | `Node2D`, `OrcView` | Dibuja el Orco con su Avatar y su pose (correr, saltar, morir) |
| `scenes/ui/hud.tscn` | `Control` | Botón de Pausa, cabezas de Vidas, nombre del Nivel y Avance |
| `scenes/ui/overlays/*.tscn` | `Control` cada uno | `ready_panel`, `countdown`, `pause_panel`, `tutorial_panel`, `finished_panel`, `game_over_panel` |

**`game.tscn`**:

```
GameSession (Node)                 game_session.gd: dueño del RunSimulation
├ World (Node2D)
│ ├ LevelView (level.tscn)
│ ├ OrcView (orc.tscn)
│ ├ TapFeedback (Node2D)           anillo dorado donde se toca
│ └ CameraRig (Camera2D)           camera_rig.gd (§3)
└ UI (CanvasLayer)
  ├ HUD (hud.tscn)
  ├ TouchZones (Control)           mitad derecha → jump; mitad izquierda → ability (vacía)
  └ Overlays (los seis paneles)
```

`GameSession` es el único que conoce `RunSimulation`:

- En `_ready`: lee `world_id` y `number`, busca el `LevelData` en `GameState.catalog`, crea `RunSimulation` y le pasa el `LevelData` a `LevelView` y el Avatar a `OrcView` y al HUD.
- En `_physics_process(delta)`: llama a `sim.step(delta)` y convierte cada `RunEvent` en una señal propia (`died`, `finished`, `tutorial_shown`…). Con `FINISHED`, llama a `GameState.complete_level()`.
- En `_process`: pasa a las vistas el estado de lectura (`orc`, `phase`, `lives`, `advance`…). Las vistas no guardan referencias al simulador.
- Entrada: las acciones `jump` y `ability` del mapa de entradas. `TouchZones` convierte los toques en esas acciones (un salto por cada dedo que baja en la mitad derecha) y la barra espaciadora sirve en escritorio. Las zonas respetan `DisplayServer.get_display_safe_area()`.
- Overlays y HUD solo emiten señales de botón (`resume_pressed`, `retry_pressed`, `levels_pressed`, `menu_pressed`, `start_pressed`) que `GameSession` traduce en órdenes al simulador o al `SceneRouter`.
- `handle_back()`: en `PLAYING`, `COUNTDOWN` o `TUTORIAL_PAUSED` llama a `pause()`; en `PAUSED`, a `resume()`; en el resto devuelve `false`, y el router vuelve al selector.

La física va en `_physics_process` a 60 Hz (`physics/common/physics_ticks_per_second=60`), así cada paso es de 1/60 s, igual que en los tests. Ninguna escena usa `get_node("../..")`: los hijos se conectan por señales en el editor o desde `GameSession`.

## 8. Dibujo (ADR 0007)

**Primera versión: dibujo por código portado de `GameRenderer.kt`.**

- `scripts/render/` tiene los *painters*: funciones estáticas que dibujan sobre un `CanvasItem` en espacio de vista. Son `BackdropPainter` (cielo, luna, cuevas), `TerrainPainter` (suelo, costra, paredes de Escalón, Fosos con pinchos), `CeilingPainter`, `ObstaclePainter` (los 4 visuales), `FinishPainter` y `OrcPainter` (los 4 Modelos con su Piel, y la cabeza para las Vidas). Es una traducción de las funciones de `GameRenderer.kt` a llamadas `draw_*` de `CanvasItem`, con la Y ya en espacio de vista.
- `LevelView._draw()` dibuja solo la parte del Nivel visible bajo la cámara y llama a `queue_redraw()` cuando la cámara se mueve. El fondo tiene parallax y va en su propio nodo.
- `OrcView` se coloca con `WorldSpace.to_view()` y en `_draw()` llama a `OrcPainter` con el Avatar, la pose y `anim_time`.
- Los colores salen de `SkinData`, `OrcModelData` y una paleta del juego portada de `CrazyOrcPalette.kt` (`scripts/render/palette.gd`). La UI no usa esa paleta, sino `ui/theme.tres`.

**Cambio a sprites, más adelante.** La costura está en las vistas. `GameSession` solo llama a su interfaz:

```gdscript
LevelView.show_level(level: LevelData) -> void
LevelView.follow(view_rect: Rect2) -> void
OrcView.show_avatar(model: OrcModelData, skin: SkinData) -> void
OrcView.update_pose(orc: OrcState, phase: Phase, death_progress: float) -> void
```

Pasar a sprites consiste en escribir otra implementación de `orc.tscn` y `level.tscn` (con `AnimatedSprite2D`, `Sprite2D` o `TileMapLayer` para el decorado) con la misma interfaz. No se toca `scripts/core/`, ni `GameSession`, ni los tests de lógica, ni los `.tres` de los Niveles: las colisiones siguen saliendo de los números de `LevelData`, no de los sprites.

## 9. Pruebas

| Dónde | Qué |
| --- | --- |
| `tests/unit/` | `RunSimulation` (10 tests portados más los nuevos), `TerrainProfile`, `OrcPhysics`, `HazardCheck`, `PlayerProgress` (3 portados más la Preselección), `SaveCodec` con fixtures, estructura del catálogo y de los 7 Niveles, `WorldSpace.to_view` |
| `tests/scenes/` | `SceneRouter`: pila, `replace`, `reset_to` y Atrás en cada pantalla (regla 14); `GameSession`: un `RunEvent` `FINISHED` marca el Nivel en `GameState`; el HUD refleja Vidas y Avance |

Todo se lanza con `tools/run-tests.sh`.

## 10. Equivalencias con Kotlin

| Kotlin | Godot |
| --- | --- |
| `GameEngine`, `GameWorldState`, `GamePhase` | `RunSimulation` (§5.1) |
| `LevelDefinition` y entidades | `LevelData` y subrecursos (datos) + `TerrainProfile` y `HazardCheck` (reglas) |
| `LevelGenerator.kt` | `mundos/*/niveles/*.tres` |
| `BiomeId`, `LevelId` | `WorldData`, `LevelData` |
| `OrcModel`, `OrcSkinColor`, `OrcAvatar` | `OrcModelData`, `SkinData`; el Avatar lo da `PlayerProgress` |
| `GameConfig` | `GameConfig` (`data/game_config.tres`) |
| `GameProgressRepository`, `PlayerProgressState` | `PlayerProgress` + `SaveCodec` + `GameState` / `SaveManager` |
| `GameResourcesCache` | `GameCatalog` cargado en el splash |
| `Navigation.kt`, `NavigationKeys.kt` | `SceneRouter` |
| `GameViewModel`, `GameScreen` | `GameSession` + `game.tscn` |
| `GameRenderer.kt` | `scripts/render/` + `LevelView`, `OrcView` |
| `Color.kt`, `CrazyOrcPalette.kt`, `Type.kt` | `ui/theme.tres` (UI) y `scripts/render/palette.gd` (mundo) |
| `EnemyEntity` | descartado |
