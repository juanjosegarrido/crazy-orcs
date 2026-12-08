# La Partida es una simulación pura con step() y eventos

Toda la Partida (física del Orco, colisiones, Vidas, Muerte, Cuenta atrás, Pausa, Avisos de tutorial y Meta) vive en un único módulo `RunSimulation` (`RefCounted`, `scripts/core/`) con una interfaz pequeña: órdenes (`start`, `jump`, `pause`, `resume`, `dismiss_tutorial`), `step(delta) -> Array[RunEvent]` y estado de solo lectura. La escena `game.tscn` (`GameSession`) lo avanza en `_physics_process`, traduce la entrada en órdenes y los eventos en señales, y no decide nada del juego.

## Opciones consideradas

- **Física de Godot** (`CharacterBody2D`, `Area2D` para Peligros): reproducir con ella las tolerancias exactas de Kotlin (aterrizaje de 9 u, Escalón de más de 10 u, márgenes de 4, 6 y 8 u, seguimiento de Cuestas) es pelear contra el motor, y la paridad solo se podría comprobar con escenas, no con tests de lógica.
- **Varios módulos pequeños expuestos a la escena** (física, colisiones, reglas de Vidas…): la escena tendría que conocer el orden de comprobación por fotograma y las transiciones de fase, que es justo la parte delicada. Esas piezas existen (`TerrainProfile`, `OrcPhysics`, `HazardCheck`), pero como costuras internas de `RunSimulation`, con sus propios tests.
- **Simulación pura única** (elegida): es el `GameEngine` de Kotlin, que ya tiene 10 tests que portar. Las reglas de `CONTEXT.md` quedan en un sitio y se prueban en headless con `step(1/60)`.

## Consecuencias

- Las reglas nuevas de la paridad (Cuenta atrás, Pausa, Avisos una vez por Partida, sin salto en el aire tras caer) entran en `RunSimulation` y en sus tests, no en las escenas.
- "Reintentar" crea un `RunSimulation` nuevo: no hay método `reset` que mantener sincronizado con el constructor.
- La Habilidad extra, cuando se diseñe, la recibirá `RunSimulation` desde el `WorldData` del Nivel.
