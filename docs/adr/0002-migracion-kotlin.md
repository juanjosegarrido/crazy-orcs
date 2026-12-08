# La migración desde Kotlin se reescribe por comportamiento

La versión Kotlin (`kotlin-original/`) es la referencia de lo que el juego hace, no código que traducir: cada pantalla, mecánica y nivel se **reescribe en Godot a partir de su comportamiento** y de sus tests (`GameEngineTest`, `GameProgressRepositoryTest`), que se portan a GDScript antes de implementar. Una traducción línea a línea arrastraría a Godot la arquitectura de Compose (estado inmutable copiado en cada fotograma, dibujo en `Canvas`) en lugar de usar escenas, señales y `Resource`.

## Consecuencias

- ~~**Y invertida.** Todas las coordenadas de niveles, velocidades y gravedad cambian de signo al pasarlas.~~ **Sustituido por el ADR 0003**: la lógica y los datos conservan la Y hacia arriba de Kotlin y solo la vista la invierte.
- **No se migran partidas.** El juego Kotlin no se ha publicado, así que no hay jugadores con progreso en `SharedPreferences`. El guardado de Godot se diseña desde cero en `user://` con `save_version`, sin leer el formato antiguo.
- `kotlin-original/` se conservó hasta comprobar la paridad (8 de diciembre de 2026). Después se retiró del repositorio y queda en la etiqueta de git `kotlin-final`.
