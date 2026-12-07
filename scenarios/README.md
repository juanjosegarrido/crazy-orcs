# Escenarios

Cada escenario tiene su propia carpeta, sus niveles y su habilidad extra. **Aún no hay escenarios definidos.**

Estructura prevista para cada uno (cuando se defina):

```
scenarios/<nombre_escenario>/
  scenario.tres        # datos del escenario (Resource): nombre, orden, habilidad, música...
  ability/             # escena y script de la habilidad extra del escenario
  levels/
    level_01.tscn
    level_02.tscn
  art/                 # tiles y fondos propios del escenario
```

Reglas:

1. El salto es común a todos los niveles y vive en el jugador (`scenes/player/`), no aquí.
2. La habilidad extra pertenece al escenario: el jugador la recibe al cargar el nivel, no la lleva cableada.
3. Nombres de carpetas y archivos en `snake_case`.
