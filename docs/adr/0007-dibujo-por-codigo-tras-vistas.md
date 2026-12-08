# Dibujo por código detrás de vistas intercambiables por sprites

La primera versión dibuja como Kotlin: `GameRenderer.kt` se porta a *painters* estáticos en `scripts/render/` que usan `draw_*` de `CanvasItem`, llamados desde el `_draw()` de dos vistas, `LevelView` (`scenes/game/level.tscn`) y `OrcView` (`scenes/player/orc.tscn`). `GameSession` solo usa la interfaz de las vistas (`show_level`, `follow`, `show_avatar`, `update_pose`), que es la costura para pasar a sprites.

## Opciones consideradas

- **Sprites desde el principio**: no hay arte hecho, y el juego se vería con rectángulos hasta tenerlo (decisión del paso 2).
- **Dibujar dentro de `GameSession`**: más rápido de portar, pero cambiar a sprites obligaría a reescribir la escena de Partida.

## Consecuencias

- Pasar a sprites es escribir otra implementación de `orc.tscn` y `level.tscn` con la misma interfaz. No cambian `scripts/core/`, `GameSession`, los `.tres` ni los tests de lógica, porque las colisiones salen de los números de `LevelData`, no del arte.
- Los painters reciben coordenadas de vista (Y hacia abajo), ya convertidas por `WorldSpace.to_view()` (ADR 0003).
- La paleta del mundo (`scripts/render/palette.gd`, de `CrazyOrcPalette.kt`) es distinta de `ui/theme.tres`, que sigue siendo la única fuente visual de la UI.
