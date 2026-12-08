# La migración desde Kotlin se reescribe por comportamiento

La versión Kotlin (`kotlin-original/`) es la referencia de lo que el juego hace, no código que traducir: cada pantalla, mecánica y nivel se **reescribe en Godot a partir de su comportamiento** y de sus tests (`GameEngineTest`, `GameProgressRepositoryTest`), que se portan a GDScript antes de implementar. Una traducción línea a línea arrastraría a Godot la arquitectura de Compose (estado inmutable copiado en cada fotograma, dibujo en `Canvas`) en lugar de usar escenas, señales y `Resource`.

## Consecuencias

- **Y invertida.** En Kotlin la Y crece hacia arriba (suelo en 0, saltar suma velocidad y la gravedad es negativa); en Godot crece hacia abajo. Todas las coordenadas de niveles, velocidades y gravedad cambian de signo al pasarlas. Es el error más probable de la migración y lo vigilan los tests portados.
- **No se migran partidas.** El juego Kotlin no se ha publicado, así que no hay jugadores con progreso en `SharedPreferences`. El guardado de Godot se diseña desde cero en `user://` con `save_version`, sin leer el formato antiguo.
- `kotlin-original/` se conserva hasta comprobar la paridad; después se retira del repositorio y queda en una etiqueta de git.
