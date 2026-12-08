# Datos en Resources con un catálogo único y la carpeta mundos/

Mundos, Niveles, Modelos, Pieles y constantes son `Resource` con `class_name` (`WorldData`, `LevelData`, `OrcModelData`, `SkinData`, `GameConfig`) guardados en `.tres`. Un `GameCatalog` (`data/catalogo.tres`) los referencia todos y es la única entrada del juego a los datos. Cada Mundo vive en `mundos/<id>/` (`mundo.tres` y `niveles/nivel_NN.tres`); la carpeta se llamaba `scenarios/` y se renombra para usar el término **Mundo** de `CONTEXT.md`, igual que la clase, que el plan llamaba `BiomeData` y pasa a `WorldData`.

## Opciones consideradas

- **`TileMapLayer` para los Niveles**: los Niveles de Kotlin son coordenadas libres, no casillas, y pasarlos a una rejilla rompería la paridad (decisión del paso 2).
- **Descubrir Mundos y Niveles recorriendo carpetas**: en un export de Android el listado de directorios de `res://` no es fiable, y el orden dependería de los nombres de archivo. El catálogo da un orden explícito.
- **Datos en código, como `LevelGenerator.kt`**: se pueden leer y comparar en un diff, pero no se editan en el inspector y mezclan datos con lógica.

## Consecuencias

- El guardado referencia Mundos, Modelos y Pieles por `id` estable (`StringName`), nunca por ruta ni por índice. Cambiar un `id` exige una migración del guardado (ADR 0008).
- Añadir un Mundo o un Nivel es crear su `.tres` y añadirlo al catálogo o a su `WorldData`. Un test recorre el catálogo y valida la estructura de cada Nivel.
- Los `Resource` no tienen reglas: `groundHeightAt` y las colisiones que en Kotlin estaban en `LevelDefinition` pasan a `scripts/core/`.
