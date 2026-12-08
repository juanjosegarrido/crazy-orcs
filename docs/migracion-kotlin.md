# Migración de Crazy Orcs: Kotlin + Compose → Godot 4

Plan por pasos para llevar a Godot todas las pantallas y funcionalidades de `kotlin-original/`. Cada paso trae el **prompt listo para copiar** en Claude Code (abierto en la carpeta `crazy-orcs`) con la skill que hay que invocar.

Reglas que valen para todos los pasos:

1. **Un paso por sesión o por mensaje.** No mezcles dos skills en el mismo mensaje.
2. **Commit al terminar cada paso** (o pide a Claude que lo haga). Una rama por hito.
3. **Cierra en el editor de Godot las escenas que Claude vaya a tocar**, o recarga al volver.
4. **Se reescribe, no se traduce línea a línea.** La referencia es el comportamiento del juego Kotlin y sus tests, no su código.
5. Prompts marcados con † usan skills de Matt Pocock que solo se lanzan a mano (escribe el nombre tal cual).

---

## 1. Inventario de lo que hay que migrar

Lo he sacado leyendo `kotlin-original/` (unas 6.100 líneas). Sirve de punto de partida para el paso 1, que lo convierte en `CONTEXT.md`.

### Pantallas

| Pantalla Kotlin | Qué hace | Destino en Godot |
| --- | --- | --- |
| `SplashScreen` | Logo "Crazy Orcs Software" (`co_vert.jpg`), barra de carga con % y texto de estado, tiempo mínimo | `scenes/ui/splash.tscn` |
| `MainScreen` | Demo "Hola Mundo" con contador de puntos | **Descartar** (confirmado en el paso 2) |
| `MainMenuScreen` | Título CRAZY ORCS, "Guerrero activo" (modelo + piel), botón "Seleccionar Avatar", tarjetas de mundo con progreso `n / total` | `scenes/ui/main_menu.tscn` |
| `AvatarSelectionScreen` | Botón Atrás, vista previa del orco, 1) elegir modelo, 2) elegir color de piel de ese modelo | `scenes/ui/avatar_selection.tscn` |
| `LevelSelectorScreen` | Niveles de un mundo con estado BLOQUEADO / DISPONIBLE / SUPERADO, preselección inteligente, botón Comenzar | `scenes/ui/level_selector.tscn` |
| `GameScreen` | Partida + HUD (botón Menú, vidas, `% META`), estado READY con botón Start, pausa de tutorial, muerte, Game Over, "¡NIVEL SUPERADO!" con Siguiente nivel / Reintentar / Niveles | `scenes/game/game.tscn` + `scenes/ui/hud.tscn` y overlays |

Navegación: Menú → Avatar (y vuelta) · Menú → Selector de niveles del mundo → Partida → (siguiente nivel / reintentar / niveles / menú). Pantalla siempre **apaisada**.

### Mecánicas (`GameEngine`, `GameModels`)

- **Avance automático** a 390 u/s (es un runner: el jugador no controla la dirección). Esto resuelve el punto 4 de "Pendiente" del README.
- **Salto y doble salto**: toque en la mitad derecha de la pantalla. Velocidades 960 y 880, gravedad −3400, máx. 2 saltos.
- **Terreno multinivel**: segmentos planos, cuestas (el orco las sigue) y escalones abruptos que matan si chocas contra la pared.
- **Peligros**: obstáculos sólidos (tronco, piedra musgosa, roca de cueva, estalagmita), fosos con pinchos (corto y largo), techos con estalactitas (Cuevas).
- **Vidas**: 5 por partida. Al morir: animación de 0,72 s con rebote (480 u/s hacia arriba, −160 si es por techo); si quedan vidas, **se reinicia el nivel desde el principio en estado READY** (hay que volver a pulsar Start) conservando las vidas; si no, Game Over, que vuelve directo al menú principal.
- **Meta**: línea de meta al final; al cruzarla, nivel superado y se guarda el progreso.
- **Tutorial**: disparadores en coordenadas del nivel que pausan el juego con título y mensaje hasta tocar la pantalla (solo nivel 1 de Tierras Tóxicas).
- **Cámara** que sigue al orco.
- Tamaño del orco 44×52. La longitud de nivel varía (de 6.800 a 9.000 u) y la Meta está 220 u antes del final (en 6.400 de 6.800 en Tierras Tóxicas 1). Valores exactos y casos límite de colisión en `docs/paridad.md`.
- **Escala**: Kotlin no dibuja 1:1, sino que muestra siempre 600 u de alto (`escala = alto / 600`), con el suelo al 81 % del alto y el orco al 17 % del ancho.
- **Botón Atrás de Android**: en la partida vuelve al selector de niveles sin confirmación (el botón "Menú" va al menú principal); en avatar y selector, al menú; en el menú, cierra la app.

⚠️ En Kotlin la **Y crece hacia arriba** (suelo en 0, saltar suma). En Godot la Y crece hacia abajo. La lógica y los datos conservan la Y de Kotlin y solo la vista la invierte (ADR 0003).

### Contenido

- **Mundos**: Tierras Tóxicas (4 niveles: Tutorial, Estándar, Extremo, Colosos) y Cuevas (3 niveles: Galerías, Abismo, Sima Profunda). Niveles hechos a mano en `LevelGenerator.kt` con coordenadas exactas.
- **Orcos**: 4 modelos (Grimjaw Señor de Guerra, Kragor Corsario Tuerto, Drek'thar Chamán Salvaje, Vorgath Coloso de Hierro) con piel por defecto, pintura de guerra y color de ojos.
- **Pieles**: 6 colores (Verde Clásico, Marrón Tierra, Cobrizo, Ceniza Oscura, Ácido Tóxico, Carmesí), elegibles por modelo.
- **Habilidad extra por Mundo**: **no existe en Kotlin**. Se diseña después de la paridad.

### Guardado (`GameProgressRepository`)

`SharedPreferences` con: modelo activo, piel elegida por cada modelo, nivel más alto superado por mundo. Los niveles se desbloquean en orden. Como el juego no está publicado, **no hay que migrar partidas**: en Godot se diseña desde cero en `user://` con `save_version`.

### Gráficos

**Todo se dibuja por código** (`GameRenderer.kt`, 1.387 líneas): fondos, suelo con fosos, techos, obstáculos, meta y los 4 orcos con sus pieles. La única imagen es el logo `co_vert.jpg`. La paleta está en `ui/theme/Color.kt` y `CrazyOrcPalette.kt`.

### Tests existentes (oráculo de la migración)

`GameEngineTest.kt` (10 tests de física, colisiones, muerte, tutorial y meta) y `GameProgressRepositoryTest.kt` (desbloqueo y preselección). Se reescriben como tests GDScript **antes** de implementar.

---

## 2. Decisiones tomadas

Resueltas en el paso 2 (detalle y resto de decisiones en `docs/paridad.md`):

1. Pantalla "Hola Mundo": **se descarta**.
2. Arte: **se porta el dibujo por código a `_draw()`**; los sprites, después y por separado.
3. Framework de tests: **GUT**.
4. Escala: mundo en unidades Kotlin (1 u = 1 px; los datos conservan la Y hacia arriba y solo la vista la invierte, ADR 0003), `Camera2D` con zoom 1,2 (720 / 600), orco anclado al 17 % del ancho y suelo al 81 % del alto. Se ajusta tras el prototipo.
5. Datos de niveles: **`Resource` `.tres`**.

---

## 3. Pasos

### Paso 0. Preparación (tú)

1. Fusiona el PR 1 en GitHub y en tu PC: `git checkout main`, `git pull`.
2. Haz commit del cambio que hizo Godot en `project.godot` y de este documento.
3. Crea la rama del hito: `git checkout -b migracion/01-contexto`.

### Paso 1. Contexto y vocabulario del juego · `domain-modeling` (Pocock)

```
Usa la skill domain-modeling.
Lee docs/migracion-kotlin.md y el código de kotlin-original/ (sobre todo game/model, game/engine, game/level, data y ui/).
Crea CONTEXT.md en la raíz con el vocabulario del juego (mundo/escenario, nivel, orco, modelo, piel, obstáculo, foso, techo, tutorial, vidas, meta, progreso) y sus reglas, en español.
Crea docs/adr/0001-motor-godot.md (Godot 4.7, GDScript, Compatibility, AAB API 36) y docs/adr/0002-migracion-kotlin.md (se reescribe por comportamiento, Y invertida, no se migran partidas).
No escribas código de juego. Haz commit al terminar.
```

### Paso 2. Lista de paridad · `grill-with-docs` † (Pocock)

```
/grill-with-docs
Contrasta CONTEXT.md y la sección "Inventario" de docs/migracion-kotlin.md con el código real de kotlin-original/.
Busca lo que falte o esté mal (constantes, textos, casos límite de colisión, orden de desbloqueo, comportamiento del botón Atrás).
Pregúntame una cosa cada vez sobre las decisiones de la sección 2 del documento.
Al final crea docs/paridad.md: tabla con cada pantalla, mecánica, nivel y dato, y una columna "Conservar / Mejorar / Descartar" con mis respuestas.
Actualiza el README: sustituye "Pendiente: qué escenarios" por los dos mundos y sus niveles, y marca el desplazamiento como automático. Commit.
```

### Paso 3. Automatización y tests · `claude-automation-recommender` + GUT

1. Instala GUT desde el editor: AssetLib → buscar "GUT" → Descargar → Instalar → activar en Proyecto → Ajustes → Plugins. (Paso tuyo.)
2. Prompt:

```
Usa la skill claude-automation-recommender para este proyecto Godot.
Godot está en C:\Users\juanj\Godot\Godot_v4.7.2-stable_win64_console.exe (no está en el PATH).
Quiero: un comando para lanzar los tests GUT en headless, un comando para exportar el preset "Android APK debug", y los permisos mínimos para ejecutarlos sin preguntar.
Crea tests/unit/test_smoke.gd con un test trivial, ejecútalo en headless y enséñame la salida.
Actualiza CLAUDE.md: framework de tests GUT y los dos comandos. Commit.
```

### Paso 4. Arquitectura · `codebase-design` (Pocock)

```
Usa la skill codebase-design.
Con CONTEXT.md, docs/paridad.md y CLAUDE.md, diseña la arquitectura Godot del juego migrado y escríbela en docs/arquitectura.md (y un ADR por decisión importante):
- Resources en scripts/resources/: BiomeData, LevelData (segmentos de terreno, obstáculos, fosos, techos, disparadores de tutorial, meta), OrcModelData, SkinData, GameConfig.
- Lógica pura RefCounted en scripts/core/: física del orco (salto, doble salto, gravedad, suelo y cuestas), colisiones, reglas de vidas y muerte, reglas de progreso y desbloqueo, serialización del guardado.
- Autoloads (máximo 3): SaveManager, GameState (avatar y progreso), SceneRouter (navegación entre pantallas, botón Atrás de Android).
- Escenas: splash, main_menu, avatar_selection, level_selector, game, hud y overlays, orco, nivel.
- Cómo se dibuja en esta primera versión (_draw() portado de GameRenderer.kt) y cómo se cambiará a sprites sin tocar la lógica.
- Conversión de coordenadas (Y invertida).
No escribas código todavía. Commit.
```

### Paso 5. Prototipo del movimiento · `prototype` (Pocock)

Rama nueva: `git checkout -b migracion/02-prototipo`.

```
Usa la skill prototype.
En prototypes/movimiento/ crea una escena desechable con el orco como rectángulo de 44x52 avanzando solo a 390 px/s, gravedad, salto 960 y doble salto 880 (física con la Y hacia arriba como en Kotlin e inversión solo al dibujar, ADR 0003), suelo plano, un tronco, un foso corto y un escalón, y cámara que le sigue.
Salto con toque en la mitad derecha de la pantalla y con la barra espaciadora.
Usa los valores de GameConfig de kotlin-original. Configúrala como escena principal temporal para probarla en el emulador.
```

Después: exporta "Android APK debug", pruébalo en el emulador y en tu móvil y compáralo con la versión Kotlin. **Si el tacto no convence, ajusta valores aquí antes de seguir.** Apunta los valores finales en `docs/paridad.md`.

### Paso 6. Plan de implementación · `superpowers:writing-plans`

```
Usa la skill superpowers:writing-plans.
Con CONTEXT.md, docs/paridad.md, docs/arquitectura.md y lo aprendido en prototypes/movimiento/, escribe docs/plans/migracion.md dividido en hitos, cada uno jugable o comprobable por sí solo:
H1. Datos y guardado: Resources, los 2 mundos, 7 niveles, 4 modelos, 6 pieles; SaveManager con save_version; reglas de progreso (tests portados de GameProgressRepositoryTest).
H2. Motor de juego: física, colisiones, muerte, vidas, meta, tutorial (tests portados de GameEngineTest) y escena game.tscn jugable con Tierras Tóxicas nivel 1 dibujado con formas simples.
H3. Los 7 niveles cargados desde sus .tres y verificados con tests de "el nivel se puede completar".
H4. Dibujo: portar GameRenderer.kt a _draw() (fondos, suelo, fosos, techos, obstáculos, meta, 4 orcos con piel).
H5. Pantallas: splash, menú principal, selección de avatar, selector de niveles, HUD y overlays, navegación y botón Atrás.
H6. Theme: ui/theme.tres y ui/DESIGN.md a partir de Color.kt y CrazyOrcPalette.kt.
H7. Paridad final en emulador y móvil.
Cada tarea con: archivos, test primero, comando de verificación. TDD con superpowers:test-driven-development. Commit.
```

### Paso 7. Ejecutar cada hito (repetir de H1 a H6)

Para cada hito, rama nueva: `git checkout -b migracion/H1-datos` (cambia el nombre).

**7a. Ejecutar** · `superpowers:executing-plans` + `superpowers:test-driven-development`

```
Usa la skill superpowers:executing-plans para ejecutar el hito H1 de docs/plans/migracion.md.
Aplica superpowers:test-driven-development en cada tarea: primero el test GUT (portado del test Kotlin equivalente si existe), verlo fallar, implementar, verlo pasar.
Lanza los tests en headless tras cada tarea y haz commit por tarea.
```

Para H3 (7 niveles independientes) puedes usar en su lugar:

```
Usa la skill superpowers:subagent-driven-development para el hito H3 de docs/plans/migracion.md: un subagente por nivel, cada uno pasa los datos de LevelGenerator.kt a mundos/<mundo>/niveles/nivel_NN.tres con las coordenadas tal cual (Y hacia arriba, ADR 0003) y su test de que el nivel existe y tiene meta alcanzable.
```

**7b. Prueba en el emulador o en tu móvil** (paso tuyo): exporta "Android APK debug" e instálalo con `adb install -r build\crazy-orcs-debug.apk`.

**7c. Verificar** · `superpowers:verification-before-completion`

```
Usa la skill superpowers:verification-before-completion para el hito H1.
Ejecuta todos los tests GUT en headless y la exportación "Android APK debug", y enséñame las salidas. Comprueba en docs/paridad.md que cada punto del hito está cubierto y márcalo.
```

**7d. Revisión y cierre** · `superpowers:requesting-code-review` → `superpowers:receiving-code-review` → `superpowers:finishing-a-development-branch`

```
Usa la skill superpowers:requesting-code-review sobre los cambios de esta rama frente a main.
Revisa especialmente: tipado estático, física en _physics_process, señales en vez de rutas de nodos, que no haya lógica de juego en las escenas de UI, y que no se haya inventado contenido que no esté en kotlin-original.
```

```
Usa la skill superpowers:receiving-code-review con los comentarios de la revisión: corrige lo que tenga sentido y explícame lo que no.
```

```
Usa la skill superpowers:finishing-a-development-branch para integrar esta rama en main.
```

Si un test falla o algo se comporta distinto que en Kotlin, para y usa:

```
Usa la skill superpowers:systematic-debugging. En Godot pasa <qué pasa>; en la versión Kotlin pasa <qué pasaba>. Busca la causa raíz comparando con kotlin-original/ antes de tocar nada.
```

### Paso 8. UI y Theme (hito H6, además del paso 7)

1. La paleta ya existe en Kotlin, así que **no hace falta UI/UX Pro Max**:

```
Crea ui/theme.tres a partir de kotlin-original/.../ui/theme/Color.kt, CrazyOrcPalette.kt y Type.kt (colores, tamaños de letra, estilos de botones y paneles) y documenta cada color y su papel en ui/DESIGN.md. Aplícalo a todas las pantallas sin estilos sueltos en los nodos.
```

2. Con capturas del emulador de cada pantalla, una herramienta por mensaje:

```
/impeccable teach
```
```
/impeccable critique  (adjunta la captura del menú principal)
```
```
Usa la skill design:accessibility-review sobre estas capturas: contraste, tamaño de texto, zonas táctiles de 48 dp y área segura en apaisado.
```

### Paso 9. Paridad final y limpieza (H7)

```
Usa la skill superpowers:verification-before-completion.
Recorre docs/paridad.md punto por punto y dime cuáles están comprobados con test, cuáles solo a mano y cuáles faltan.
```

Cuando todo esté en verde y lo hayas jugado en el móvil:

1. Quita la escena del prototipo de la configuración y borra `prototypes/movimiento/`.
2. `git push origin kotlin-final` (la etiqueta) y luego `git rm -r kotlin-original` en una rama propia. La versión Kotlin queda en la etiqueta.
3. Prompt de cierre:

```
/handoff
Resume el estado del juego tras la migración para la próxima sesión: qué hay, qué se decidió y qué queda (sprites, habilidades por Mundo, icono de 512 px para Play).
```

### Después de la migración

- **Habilidad extra por Mundo** (lo nuevo del README): cadena D del mapa, empezando por `superpowers:brainstorming`.
- **Icono** del juego (lo exige Google Play).
- **Sprites** en lugar del dibujo por código, si lo decides en el paso 2.

---

## Riesgos

1. **Física con la Y invertida**: era el error más probable. El ADR 0003 lo reduce a una sola función (`WorldSpace.to_view`) con su test; los tests portados de Kotlin vigilan el resto. No te saltes el "test primero".
2. **Dibujo por código**: portar 1.387 líneas de `GameRenderer.kt` es mucho trabajo mecánico. Si decides ir a sprites, sáltate H4 y encarga el arte aparte.
3. **Tacto en el móvil**: el emulador no reproduce bien la latencia táctil. Valida el paso 5 en un móvil real.
4. **Editor de Godot abierto**: puede sobrescribir `.tscn` y `project.godot` que Claude acaba de editar. Cierra las escenas antes de cada hito.
5. **Alcance**: no mezcles las habilidades nuevas con la migración. Primero paridad, después novedades.
