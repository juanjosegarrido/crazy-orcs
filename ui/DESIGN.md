# DESIGN.md: sistema visual de Crazy Orcs

> **Pendiente.** Se rellena en la cadena E del mapa de skills (UI/UX Pro Max con `--persist` → `ui/theme.tres`).

`ui/theme.tres` es la **única fuente de verdad visual**. Está asignado en Ajustes del proyecto → GUI → Theme → Custom, así que todos los nodos Control lo heredan. No se crean otros Theme ni se sobrescriben colores o fuentes en nodos sueltos.

Cuando se defina, documentar aquí:

1. Paleta (colores y su papel).
2. Tipografías y tamaños.
3. Estilos de botones, paneles y HUD.
4. Tamaño mínimo de zona táctil (48 dp) y márgenes de área segura.
