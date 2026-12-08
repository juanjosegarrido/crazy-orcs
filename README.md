# Crazy Orcs

Juego de plataformas 2D para Android hecho con **Godot 4** (GDScript). En desarrollo local, sin publicar.

## El juego

Un orco atraviesa niveles llenos de peligros con **desplazamiento automático**: corre solo a velocidad constante, como en un runner, y el jugador solo decide cuándo saltar. El estilo es el de los plataformas clásicos, pero más **frenético**: el ritmo no para y hay que reaccionar rápido.

Se migró desde una versión anterior en Kotlin, que ya no está en el repositorio: queda en la etiqueta de git `kotlin-final` (`git checkout kotlin-final -- kotlin-original` para recuperarla). El vocabulario y las reglas están en [`CONTEXT.md`](CONTEXT.md), y lo que se conservó, mejoró o descartó, en [`docs/paridad.md`](docs/paridad.md).

- **Mundos:** los niveles se agrupan en **Mundos**, cada uno con su aspecto y sus propios peligros. Dentro de un Mundo, los niveles se desbloquean en orden; los Mundos no se bloquean entre sí.
- **Salto:** el orco siempre puede saltar, en todos los niveles, tocando la mitad derecha de la pantalla. En el aire puede encadenar un doble salto.
- **Vidas:** 5 por partida. Al tocar un peligro, el nivel vuelve a la salida y arranca tras una cuenta atrás; sin vidas, Game Over.
- **Habilidad extra:** cada Mundo dará al orco una habilidad adicional ligada a sus características, que se usará con la mitad izquierda de la pantalla. *(Pendiente: definir cada habilidad, después de la migración.)*

### Mundos y niveles

| Mundo | Nivel | Nombre | Qué introduce |
| --- | --- | --- | --- |
| Tierras Tóxicas | 1 | Tutorial | Obstáculo, foso corto, doble salto y escalón, con avisos de tutorial |
| Tierras Tóxicas | 2 | Estándar | Troncos, piedras y fosos cortos y largos |
| Tierras Tóxicas | 3 | Extremo | Trampas encadenadas, cuestas y poco espacio entre peligros |
| Tierras Tóxicas | 4 | Colosos | Obstáculos gigantes que exigen doble salto |
| Cuevas | 1 | Galerías | Techos con estalactitas y estalagmitas |
| Cuevas | 2 | Abismo | Techos bajos |
| Cuevas | 3 | Sima Profunda | Terreno multinivel con caídas bajo techo |

### Pendiente de decidir

1. Habilidad extra de cada Mundo.
2. Estilo artístico definitivo: de momento se porta el dibujo por código de la versión Kotlin; los sprites, después.
3. Nombre de paquete definitivo para Android (`com.<tu_estudio>.crazyorcs`). No se puede usar `com.example`; tras la primera subida a Play queda fijo.
4. Enemigos móviles: idea sin diseñar, fuera de la migración.

Ya decidido: desplazamiento automático, controles táctiles (mitad derecha para saltar, izquierda reservada para la habilidad), vidas con reinicio del nivel y framework de tests **GUT**.

## Requisitos

- Godot 4.7 (estándar, **no** la versión .NET).
- Para exportar a Android: Android SDK, JDK 17 y la plantilla de compilación de Android instalada desde el editor.

## Abrir el proyecto

1. Abre Godot → **Importar** → selecciona `project.godot` de esta carpeta.
2. La primera apertura crea `.godot/` (caché local, no se versiona).

## Estructura

```
project.godot        Configuración del proyecto (renderizador Compatibility, apaisado)
scenes/              Escenas reutilizables
  ui/splash.tscn     Escena de arranque (carga el catálogo y abre el menú)
  game/              Partida (game.tscn) y vista del Nivel
  player/            Vista del orco
  ui/                Splash, menús, HUD y overlays
mundos/              Un subdirectorio por Mundo, con sus niveles (ver mundos/README.md)
data/                Catálogo, GameConfig, modelos de orco y pieles (.tres)
scripts/
  core/              Lógica pura sin nodos (RefCounted): la que cubren los tests
  autoload/          SaveManager, GameState y SceneRouter
  resources/         Definiciones de Resource (class_name) para datos
  game/              Scripts de la escena de Partida
  render/            Dibujo por código (portado de GameRenderer.kt)
  ui/                Scripts de pantallas
assets/              Sprites, audio y fuentes compartidos
ui/theme.tres        Única fuente de verdad visual (documentada en ui/DESIGN.md)
prototypes/          Escenas desechables para probar ideas
tests/               Tests (unit/, scenes/) y fixtures/saves/ para guardados de versiones anteriores
docs/adr/            Decisiones de arquitectura
addons/              Addons de Godot (GUT, framework de tests)
build/               Salida de exportación (ignorada por git y por Godot)
```

## Decisiones técnicas

- **GDScript** con tipado estático, sin C#.
- **Renderizador Compatibility** (OpenGL ES 3), para llegar a más móviles.
- **Android:** exportación con Gradle build, formato AAB, API objetivo 36.
- **Guardado** en `user://` con campo `save_version` desde la primera versión.
