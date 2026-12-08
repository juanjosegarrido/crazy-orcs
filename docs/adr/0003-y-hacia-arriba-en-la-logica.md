# La lógica usa la Y hacia arriba; solo la vista la invierte

Sustituye el punto "Y invertida" del ADR 0002. Los Niveles (`.tres`), la lógica de `scripts/core/` y sus tests trabajan en las coordenadas de Kotlin: unidades de Kotlin, suelo en y = 0, Y hacia arriba, saltar suma y gravedad −3.400. La inversión a la Y de Godot (hacia abajo) se hace en **un único punto**, `WorldSpace.to_view()`, que usan las vistas y la cámara para dibujar.

## Opciones consideradas

- **Invertir en los datos** (lo que decía el ADR 0002): cada coordenada, velocidad y la gravedad cambian de signo al pasarlas a los `.tres` y a los tests. Hay cientos de números con un signo que recordar, y un error en uno solo hace un Nivel injugable sin que se note a simple vista.
- **Invertir solo en la vista** (elegida): los niveles y los 13 tests de Kotlin se copian sin tocar signos, y el riesgo se concentra en una función con su test.

## Consecuencias

- El que lea el código de `scripts/core/` debe saber que "arriba" es +Y, al revés que en el resto de Godot. Va escrito al principio de cada archivo de `scripts/core/` y en `docs/arquitectura.md` §3.
- La lógica no usa `CharacterBody2D` ni el motor de física de Godot: las colisiones son las de Kotlin, calculadas a mano (ADR 0004).
