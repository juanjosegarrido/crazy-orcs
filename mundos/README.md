# Mundos

Cada **Mundo** (`CONTEXT.md`) tiene su propia carpeta con sus Niveles. Hay dos: `tierras_toxicas/` (4 Niveles) y `cuevas/` (3 Niveles). Sus datos se pasan desde `kotlin-original/.../LevelGenerator.kt` en el hito H3.

```
mundos/<id>/
  mundo.tres           # WorldData: id, nombre, subtítulo y lista ordenada de Niveles
  niveles/
    nivel_01.tres      # LevelData: Tramos, Obstáculos, Fosos, Techos, Avisos y Meta
    nivel_02.tres
```

Cuando se diseñe la Habilidad extra, irá en `WorldData`, con su escena y script en `mundos/<id>/habilidad/`.

Reglas:

1. El `id` del Mundo es el nombre de su carpeta y no cambia: el guardado lo usa (ADR 0005).
2. Coordenadas en unidades de Kotlin con la Y hacia arriba (suelo en y = 0), copiadas tal cual (ADR 0003).
3. El Salto es común y vive en la lógica del Orco, no aquí. La Habilidad extra pertenece al Mundo: el Orco la recibe al cargar el Nivel, no la lleva cableada.
4. Cada Mundo nuevo se añade a `data/catalogo.tres`.
5. Nombres de carpetas y archivos en `snake_case`.
