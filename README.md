# Crazy Orcs

Juego de plataformas 2D para Android hecho con **Godot 4** (GDScript). En desarrollo local, sin publicar.

## El juego

Un orco avanza por niveles de **desplazamiento continuo** llenos de obstáculos. El estilo es el de los plataformas clásicos, pero más **frenético**: el ritmo no para y hay que reaccionar rápido.

- **Escenarios:** el juego tendrá varios escenarios, cada uno con sus propios niveles. *(Pendiente: qué escenarios, cuántos y en qué orden.)*
- **Salto:** el orco siempre puede saltar, en todos los niveles.
- **Habilidad extra:** en cada escenario el orco tiene una habilidad adicional ligada a las características de ese escenario. *(Pendiente: definir cada habilidad.)*

### Pendiente de decidir

1. Escenarios: lista, temática y orden.
2. Habilidad extra de cada escenario.
3. Número de niveles por escenario y curva de dificultad.
4. Desplazamiento: ¿automático (el orco avanza solo, tipo runner) o controlado por el jugador con la cámara siempre avanzando?
5. Controles táctiles (botones en pantalla, zonas de toque, gestos).
6. Qué pasa al fallar (vidas, reinicio del nivel, puntos de control).
7. Estilo artístico (pixel art u otro) y resolución base.
8. Nombre de paquete definitivo para Android (`com.<tu_estudio>.crazyorcs`). No se puede usar `com.example`; tras la primera subida a Play queda fijo.
9. Framework de tests: GUT o GdUnit4 (solo uno).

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
  main.tscn          Escena de arranque (vacía por ahora)
  player/            El orco
  obstacles/         Obstáculos comunes a varios escenarios
  ui/                Menús y HUD
  common/            Piezas compartidas (cámara, transiciones...)
scenarios/           Un subdirectorio por escenario, con sus niveles y su habilidad (ver scenarios/README.md)
scripts/
  core/              Lógica pura sin nodos (RefCounted): la que cubren los tests
  autoload/          Singletons globales (pocos y con propósito claro)
  resources/         Definiciones de Resource (class_name) para datos
  player/            Scripts del orco
assets/              Sprites, audio y fuentes compartidos
ui/theme.tres        Única fuente de verdad visual (documentada en ui/DESIGN.md)
prototypes/          Escenas desechables para probar ideas
tests/               Tests (unit/, scenes/) y fixtures/saves/ para guardados de versiones anteriores
docs/adr/            Decisiones de arquitectura
addons/              Addons de Godot (framework de tests cuando se elija)
build/               Salida de exportación (ignorada por git y por Godot)
```

## Decisiones técnicas

- **GDScript** con tipado estático, sin C#.
- **Renderizador Compatibility** (OpenGL ES 3), para llegar a más móviles.
- **Android:** exportación con Gradle build, formato AAB, API objetivo 36.
- **Guardado** en `user://` con campo `save_version` desde la primera versión.
