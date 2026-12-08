# Guardado en JSON con un SaveCodec puro y versionado

El Progreso se guarda en `user://save.json`. El formato lo define `SaveCodec` (`RefCounted`, `scripts/core/`): `encode(progress) -> Dictionary` y `decode(data, catalog) -> PlayerProgress`, con `save_version` (empieza en 1) y migraciones encadenadas. `decode` nunca falla: los ids desconocidos vuelven a su valor por defecto y los números se limitan al rango de cada Mundo, como hacía Kotlin con `runCatching` y `coerceIn`.

## Opciones consideradas

- **`ConfigFile` o `ResourceSaver` (`.tres` en `user://`)**: un `.tres` guardado por el usuario puede cargar scripts al leerse, y los dos formatos atan el guardado a clases de Godot. Un `Dictionary` en JSON se lee y se compara en los fixtures.
- **Migrar el `SharedPreferences` de Kotlin**: descartado en el ADR 0002, porque el juego no se publicó.

## Consecuencias

- Cambiar el formato exige subir `SAVE_VERSION`, añadir la migración y guardar un ejemplo de la versión anterior en `tests/fixtures/saves/` (`CLAUDE.md`).
- `SaveCodec` se prueba sin disco. `SaveManager` solo mueve bytes y se prueba por separado.
