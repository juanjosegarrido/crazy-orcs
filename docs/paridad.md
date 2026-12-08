# Lista de paridad: Kotlin → Godot

Qué hace la versión Kotlin (`kotlin-original/`) y qué se hará en Godot con cada pantalla, mecánica, nivel y dato. Las decisiones se tomaron en el paso 2 de `docs/migracion-kotlin.md`. El vocabulario es el de `CONTEXT.md`. Coordenadas en unidades Kotlin (u), con la **Y hacia arriba**: en Godot solo la vista la invierte (ADR 0003).

- **Conservar**: igual que en Kotlin.
- **Mejorar**: cambia respecto a Kotlin, por decisión explícita.
- **Descartar**: no se migra.

La columna **Comprobado** se rellenó en H7 (8 de diciembre de 2026): el test que lo cubre, la comprobación a mano o "falta". Suite: 212 tests en verde.

## Pantallas

| Pantalla | Kotlin | Godot | Decisión | Comprobado |
| --- | --- | --- | --- | --- |
| Splash | Logo `co_vert.jpg`, barra con %, 4 textos de carga falsos con esperas de 420 ms, mínimo 2,8 s | Logo y barra que refleja la carga real (`ResourceLoader` en hilo), sin textos falsos, mínimo 1 s | Mejorar | test (`test_splash`) · a mano (escritorio) |
| "Hola Mundo" (`MainScreen`) | Demo de la plantilla, inalcanzable desde la navegación | Nada (ni ViewModel, ni `DataRepository`, ni sus tests) | Descartar | revisión de código: no se ha portado nada |
| Menú principal | "CRAZY ORCS", panel "GUERRERO ACTIVO" (Modelo, título y "Piel: …"), botón "Seleccionar Avatar", "SELECCIONAR MUNDO", tarjeta por Mundo con subtítulo, "Progreso: n / total niveles" y "Niveles >", pie "Elige un mundo para ver y desbloquear sus niveles" | Igual | Conservar | test (`test_main_menu`) · a mano (escritorio y emulador) |
| Selección de Avatar | Botón "Atrás", "SELECCIÓN DE AVATAR", vista previa con nombre, título, "Piel: …" y descripción; "1. MODELO DE ORCO" (4); "2. COLOR DE PIEL DE {MODELO}" (6) | Igual | Conservar | test (`test_avatar_selection`) · a mano (escritorio) |
| Selector de niveles | "Atrás", nombre del Mundo en mayúsculas, "Superados: n/total • Selecciona nivel", Avatar activo; fila por Nivel con número (o "X" si está **Bloqueado**), `shortLabel`, subtítulo (o "Supera el Nivel n−1 para desbloquear") y BLOQUEADO / DISPONIBLE / SUPERADO; tocar una fila solo la selecciona; "Nivel seleccionado: …" y "Comenzar" | Igual, con la **Preselección** nueva (ver Progreso) | Conservar | test (`test_level_selector`) · a mano (escritorio y emulador) |
| Partida: HUD | Botón "Menú", Vidas como cabezas del Avatar, "{Mundo} • Nivel n • META: X%" y barra | Botón de **Pausa** en lugar de "Menú"; el resto igual, con el **Avance** corregido | Mejorar | test (`test_hud`, `test_game_session`) · a mano (emulador) |
| Partida: Preparado | Panel "{Modelo} • {Mundo} • Nivel n", "Toca la mitad derecha de la pantalla para saltar / doble salto", botón "Start" | Igual, pero solo al entrar en el Nivel y con "Reintentar" | Conservar | test (`test_overlays`, `test_game_flow`) · a mano (emulador) |
| Partida: Cuenta atrás | No existe: tras una Muerte se vuelve a Preparado | 3-2-1 de 1,5 s (en `GameConfig`) tras cada Muerte con Vidas; después arranca sola | Mejorar | test (`test_run_simulation`, `test_overlays`) |
| Partida: Pausa | No existe | Panel: "Continuar", "Reintentar", "Niveles", "Menú" | Mejorar | test (`test_overlays`, `test_game_flow`) · a mano (emulador) |
| Partida: Pausa de tutorial | Fondo negro al 58 %, título, mensaje y "Toca cualquier lugar de la pantalla para continuar" | Igual | Conservar | test (`test_tutorial`, `test_overlays`, `test_game_flow`) · a mano (emulador) |
| Partida: Game Over | Sin pantalla: vuelve directo al menú principal | Panel de Game Over con "Reintentar" (5 Vidas) y "Niveles" | Mejorar | test (`test_game_flow`, `test_overlays`) |
| Partida: Nivel superado | "¡NIVEL SUPERADO!", "{Modelo} conquistó {Mundo} • Nivel n.", "Siguiente Nivel" (si existe en el Mundo), "Reintentar", "Niveles" | Igual, con el texto "{Modelo} ha superado {Mundo} • Nivel n." | Mejorar | test (`test_overlays`, `test_game_flow`) |
| Indicador de toque | Anillo dorado con flecha donde se toca para saltar (se encoge 220 ms y se desvanece 680 ms) | Igual | Conservar | test (`test_tap_feedback`) |

## Navegación y botón Atrás

| Caso | Kotlin | Godot | Decisión | Comprobado |
| --- | --- | --- | --- | --- |
| Menú → Avatar → Atrás | Vuelve al menú | Igual | Conservar | test (`test_avatar_selection`, `test_scene_router`) |
| Menú → Mundo | Selector de niveles de ese Mundo | Igual | Conservar | test (`test_main_menu`) · a mano (emulador) |
| Selector → Comenzar | Partida con el **Guerrero activo** de ese momento | Igual | Conservar | test (`test_level_selector`) · a mano (emulador) |
| Siguiente nivel | Sustituye la Partida por la del siguiente Nivel con el mismo Avatar | Igual | Conservar | test (`test_game_flow`) |
| "Niveles" | Vuelve al selector del Mundo | Igual | Conservar | test (`test_game_flow`) |
| "Menú" en la Partida | Menú principal al instante, sin confirmación | Va dentro de la Pausa | Mejorar | test (`test_game_flow`) |
| Atrás en el menú principal | Cierra la app | Igual | Conservar | test (`test_scene_router`) · a mano (emulador) |
| Atrás en Avatar o en el Selector | Vuelve al menú | Igual | Conservar | test (`test_scene_router`) |
| Atrás en la Partida, en juego o en Pausa de tutorial | Vuelve al Selector sin confirmación | Abre la Pausa | Mejorar | test (`test_game_flow`, `test_scene_router`) · a mano (emulador) |
| Atrás con la Pausa abierta | No existe | Cierra la Pausa y sigue el juego | Mejorar | test (`test_game_flow`) · a mano (emulador) |
| Atrás en Preparado, Game Over o Nivel superado | Vuelve al Selector | Igual | Conservar | test (`test_game_flow`) |
| Orientación | Siempre horizontal (sensor) | Igual | Conservar | test (`test_project_settings`) |

## Mecánicas

| Mecánica | Kotlin | Godot | Decisión | Comprobado |
| --- | --- | --- | --- | --- |
| Carrera automática | 390 u/s constantes desde Start | Igual | Conservar | test (`test_run_simulation`) |
| Salto | Toque en la mitad derecha (x ≥ 50 %), uno por dedo que baja; 960 u/s | Igual, más la acción `jump` (barra espaciadora en escritorio) | Conservar | test (`test_touch_zones`, `test_orc_physics`) · a mano (emulador) |
| Doble salto | 880 u/s, máximo 2 saltos, se repone al tocar suelo | Igual | Conservar | test (`test_orc_physics`) |
| Caer sin haber saltado | Conserva los 2 saltos, los dos de 880 (se puede salir de un Foso en el que ya has caído) | Sin ningún salto hasta tocar suelo: el Doble salto solo existe tras un Salto desde el suelo | Mejorar | test (`test_orc_physics`) |
| Mitad izquierda | No hace nada | Reservada para la Habilidad extra; acción `ability` vacía | Mejorar | test (`test_touch_zones`, `test_game_session`) |
| Gravedad | −3.400 u/s² | Igual, con el mismo signo: la lógica usa la Y hacia arriba (ADR 0003) | Conservar | test (`test_resources`, `test_orc_physics`) |
| Paso de física | Delta limitado a 0,05 s | Física en `_physics_process`; mantener el tope si el paso es variable | Conservar | test (`test_run_simulation`, `test_project_settings`) |
| Cuestas | El Orco las sigue si el desnivel del paso es ≤ max(0,75·v·dt, 10) | Igual | Conservar | test (`test_orc_physics`, `test_run_simulation`) |
| Aterrizaje | Tolerancia de 9 u sobre el suelo; el pie delantero (−10 u) permite subir a un borde más alto | Igual | Conservar | test (`test_orc_physics`, `test_all_levels`) |
| Escalón | Mata si sube más de 10 u y el Orco no está a ≤ 9 u de su borde; zona de choque de 14 u de ancho; márgenes del Orco de 6 u | Igual | Conservar | test (`test_terrain_profile`, `test_run_simulation`) |
| Caída | Bajada brusca, no mata | Igual | Conservar | test (`test_run_simulation`) |
| Obstáculo | Caja con margen de 6 u (Orco) y 3 u (Obstáculo); tocar por cualquier lado, también por arriba, mata | Igual | Conservar | test (`test_hazard_check`) |
| Foso | Sin suelo si el centro del Orco está a más de 4 u de los bordes; los pinchos matan a 28 u por debajo del borde (54 de profundidad − 26 de pincho), con márgenes de 8 u (Orco) y 4 u (Foso) | Igual | Conservar | test (`test_hazard_check`, `test_run_simulation`) |
| Techo | Mata si la cabeza del Orco llega a `ceilingY − stalactiteHeight` en su tramo (márgenes laterales de 6 u) | Igual | Conservar | test (`test_hazard_check`, `test_run_simulation`) |
| Enemigos | `EnemyEntity` preparada que ningún Nivel usa | Nada; queda en el README como idea pendiente | Descartar | revisión de código: no existe |
| Orden de comprobación por fotograma | Movimiento → Peligros → Meta → Avisos. Si en el mismo fotograma hay Peligro y Meta, gana la Muerte | Igual | Conservar | test (`test_run_simulation_finish_pause`, `test_tutorial`) |
| Muerte | 0,72 s; rebote de 480 u/s hacia arriba (−160 si es por Techo); la caída se para a 0,8 × alto del Orco bajo el suelo | Igual | Conservar | test (`test_run_simulation`) |
| Tras una Muerte con Vidas | El Nivel vuelve a Preparado con las Vidas que queden; hay que pulsar Start | Vuelve a la salida y arranca tras la Cuenta atrás | Mejorar | test (`test_run_simulation`) |
| Vidas | 5 por Partida | Igual | Conservar | test (`test_run_simulation`) |
| Meta | 36 × 150 u; se alcanza cuando el borde delantero del Orco llega a su x; el Orco se para pegado a ella | Igual | Conservar | test (`test_run_simulation_finish_pause`) |
| Avance ("META: X%") | `x / longitud total`: nunca llega al 100 % (≈ 93 % en Tierras Tóxicas 1) | `x / (x de la Meta − ancho del Orco)`, limitado a 0-100 %: llega al 100 % al cruzar la Meta | Mejorar | test (`test_run_simulation_finish_pause`, `test_hud`) |
| Avisos de tutorial | Pausan al pasar por su x; vuelven a salir todos tras cada Muerte | Una vez por Partida; en una Partida nueva vuelven a salir | Mejorar | test (`test_tutorial`) |
| Cámara | x = x del Orco, que va anclado al 17 % del ancho; y = 0,68 × altura del suelo, con suavizado de 6/s | Igual | Conservar | test (`test_camera`) · a mano (emulador) |
| Escala | Siempre 600 u de alto en pantalla (`alto / 600`, mínimo 0,34); suelo al 81 % del alto | Mundo en unidades Kotlin (1 u = 1 px) y `Camera2D` con zoom 1,2 en 1280 × 720; Orco al 17 % del ancho y suelo al 81 % del alto | Conservar | test (`test_camera`) · a mano (emulador: Orco al 17 %, suelo al 81 %) |

## Niveles

Todos con suelo base en y = 0 y el Terreno prolongado 400 u más allá de la longitud. Datos exactos en `LevelGenerator.kt`; se pasan a `mundos/<id>/niveles/nivel_NN.tres` (`LevelData`) tal cual, con la Y hacia arriba (ADR 0003).

| Mundo | Nivel | Nombre | Longitud | Meta (x, y) | Obstáculos | Fosos (corto / largo) | Techos | Terreno | Avisos | Decisión | Comprobado |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Tierras Tóxicas | 1 | Tutorial | 6.800 | 6.400, 52 | 2 (tronco, piedra) | 1 / 1 | 0 | Plano y Escalón de +52 en 5.200 | 4 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Tierras Tóxicas | 2 | Estándar | 7.920 | 7.700, 0 | 7 (alturas de 74 a 95) | 2 / 2 | 0 | Plano | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Tierras Tóxicas | 3 | Extremo | 8.400 | 8.180, 0 | 6 (de 84 a 96) | 2 / 3 | 0 | Cuestas 0→72, 72→18 y 66→0; Escalón de +48 en 5.200 | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Tierras Tóxicas | 4 | Colosos | 9.000 | 8.780, 0 | 8, de ellos 4 gigantes (de 154 a 162) | 1 / 1 | 0 | Cuestas 0→82, 82→20 y 70→0; Escalón de +50 en 6.200 | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Cuevas | 1 | Galerías | 7.920 | 7.700, 0 | 6 (estalagmita y roca, de 70 a 80) | 2 / 2 | 4 (techo entre 256 y 308) | Plano | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Cuevas | 2 | Abismo | 8.600 | 8.380, 0 | 7 (de 74 a 82) | 2 / 3 | 4 (techo entre 240 y 264) | Plano | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |
| Cuevas | 3 | Sima Profunda | 8.200 | 7.980, 0 | 6 (de 68 a 82) | 0 / 1 | 6 (techo entre 232 y 398) | Cuestas 0→120 y 48→115; Caídas 120→0 en 3.100 y 115→0 en 6.200 bajo Techo bajo; Escalón de +48 en 4.200 | 0 | Conservar | test (`test_level_*`, `test_all_levels`) · a mano (capturas) |

Textos de los Avisos de Tierras Tóxicas 1 (Conservar):

| x | Título | Mensaje |
| --- | --- | --- |
| 1.100 | SALTO BÁSICO | Toca la mitad derecha de la pantalla para saltar por encima del tronco. |
| 2.250 | FOSO CON PINCHOS | ¡Cuidado con el suelo! Un salto normal basta para cruzar este foso corto. |
| 3.450 | DOBLE SALTO | ¡Foso largo! Pulsa de nuevo en el aire para encadenar un doble salto. |
| 4.780 | SALTO ABRUPTO | ¡Escalón vertical en el terreno! Salta antes de llegar al muro o chocarás contra él. |

Subtítulos de Mundos y Niveles: se copian tal cual de `GameModels.kt` (`BiomeId.subtitle`, `LevelId.shortLabel`, `displayName` y `subtitle`). Conservar.

## Datos

| Dato | Kotlin | Godot | Decisión | Comprobado |
| --- | --- | --- | --- | --- |
| `GameConfig` | Orco 44 × 52, 390 u/s, gravedad −3.400, saltos de 960 / 880, 2 saltos, 5 Vidas, Muerte de 0,72 s, Meta 36 × 150 | `Resource` `GameConfig` con los mismos valores, más la duración de la Cuenta atrás (1,5 s) | Conservar | test (`test_resources`, `test_catalog`) |
| Mundos | 2, con nombre, subtítulo y número de Niveles | `Resource` por Mundo | Conservar | test (`test_catalog`) |
| Niveles | Código en `LevelGenerator.kt` | `Resource` `.tres` por Nivel (Tramos, Obstáculos, Fosos, Techos, Avisos, Meta y longitud) | Conservar (cambia el formato) | test (`test_level_*`, `test_all_levels`) |
| Modelos | 4, con nombre, título, descripción, Piel por defecto, pintura de guerra y color de ojos (`GameModels.kt`) | `Resource` por Modelo | Conservar | test (`test_catalog`) |
| Pieles | 6, con color base, sombra y brillo | `Resource` por Piel | Conservar | test (`test_catalog`) |
| Guerrero activo por defecto | Grimjaw con Verde Clásico | Igual | Conservar | test (`test_player_progress`) |
| Piel y Guerrero activo | Elegir un Modelo lo activa; la Piel se elige para el Modelo activo; cada Modelo recuerda la suya | Igual (regla 10 reformulada) | Conservar | test (`test_player_progress`, `test_avatar_selection`) |
| Desbloqueo | El Nivel n está **Disponible** si el n−1 está **Superado**; el 1 siempre; los Mundos son independientes; volver a superar uno anterior no cambia nada | Igual | Conservar | test (`test_player_progress`) |
| Preselección | Último Nivel **Superado** (el 1 si no hay ninguno) | Siguiente Nivel **Disponible** sin superar; el 1 si no hay ninguno Superado; el último si están todos Superados | Mejorar | test (`test_player_progress`, `test_level_selector`) |
| Guardado | `SharedPreferences`: Modelo activo, Piel por Modelo y Nivel más alto Superado por Mundo; los valores corruptos vuelven al valor por defecto | `user://` con `save_version`, los mismos datos y la misma tolerancia a valores inválidos; sin migrar partidas de Kotlin | Mejorar (cambia el formato) | test (`test_save_codec`, `test_save_manager`, `test_game_state`) |

## Valores validados en el prototipo (paso 5)

Probado con `prototypes/movimiento/` en el emulador (8 de diciembre de 2026): el salto se siente bien con los valores de Kotlin, así que se **conservan sin cambios**.

| Valor | Final |
| --- | --- |
| Velocidad de carrera | 390 u/s |
| Gravedad | −3.400 u/s² |
| Salto / Doble salto | 960 / 880 u/s |
| Cuenta atrás tras morir | 1,5 s |
| Zoom de cámara | alto / 600 (1,2 en 720 px) |

**Confirmado en un móvil real** (8 de diciembre de 2026, APK de la migración completa): el tacto del salto es correcto; los valores no cambian. Si más adelante hace falta ajustar algo, se cambia aquí y en `data/game_config.tres`.

## Técnico

| Tema | Decisión |
| --- | --- |
| Arte | Portar `GameRenderer.kt` a `_draw()` (fondos, suelo, Fosos, Techos, Obstáculos, Meta, 4 Orcos con Piel, cabezas de Vidas); los sprites, después y por separado |
| Tests | GUT. Se portan `GameEngineTest` (10) y `GameProgressRepositoryTest` (3), ajustados a las decisiones Mejorar (Avance, Preselección, Avisos, Cuenta atrás, salto tras caer) |
| Paleta y tipografía | `Color.kt`, `CrazyOrcPalette.kt` y `Type.kt` → `ui/theme.tres` y `ui/DESIGN.md` (hito H6) |

## Decisiones para el paso 4 (arquitectura)

1. **Renombrar `scenarios/` a `mundos/`**, para alinearlo con el término **Mundo** de `CONTEXT.md`. **Hecho en el paso 4**: carpeta renombrada, "escenario" cambiado por "Mundo" en `CLAUDE.md` y en `mundos/README.md`, y el Resource se llama `WorldData` en lugar de `BiomeData` (ADR 0005, `docs/arquitectura.md`).
