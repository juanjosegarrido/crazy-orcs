# Tres autoloads: SaveManager, GameState y SceneRouter

El juego tiene exactamente tres autoloads, en este orden de carga:

1. **`SaveManager`**: lee y escribe `user://save.json` de forma atómica (temporal + renombrado). No conoce el formato.
2. **`GameState`**: carga el `GameCatalog` y el `PlayerProgress` (con `SaveCodec`), expone las acciones del jugador sobre el Progreso, guarda tras cada cambio y emite `progress_changed`.
3. **`SceneRouter`**: una pila de pantallas (como el `backStack` de Kotlin), con `go_to`, `back`, `replace` y `reset_to`. Gestiona el botón Atrás de Android: `quit_on_go_back=false`, captura `NOTIFICATION_WM_GO_BACK_REQUEST` y pregunta primero a la pantalla actual con `handle_back() -> bool`.

## Opciones consideradas

- **Juntar `SaveManager` en `GameState`**: tendría un autoload menos, pero mezclaría el acceso a disco con el estado del juego. Separado, `SaveManager` es el adaptador de la costura del disco y los tests de `scenes/` pueden sustituirlo por uno en memoria.
- **Navegación con `change_scene_to_file` desde cada pantalla**: cada pantalla tendría que saber adónde vuelve Atrás, y la regla 14 de `CONTEXT.md` quedaría repartida. El router la tiene en un sitio, y la única excepción (la Partida abre la Pausa) la decide la propia pantalla con `handle_back()`.

## Consecuencias

- Ningún autoload contiene reglas del juego: están en `PlayerProgress` y `RunSimulation` (`scripts/core/`), que se prueban sin autoloads.
- Crear un cuarto autoload requiere preguntar antes (`CLAUDE.md`) y un ADR que sustituya a este.
- Las pantallas reciben sus parámetros con `setup(params)` antes de entrar en el árbol, no leyéndolos de un autoload.
