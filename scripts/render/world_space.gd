class_name WorldSpace
extends RefCounted
## Única conversión mundo → vista (ADR 0003). Mundo: Y hacia arriba. Vista: Y de Godot, hacia abajo.


static func to_view(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)


## Rectángulo de mundo apoyado en `base_y` y de altura `h`, en espacio de vista.
static func rect_to_view(x: float, base_y: float, w: float, h: float) -> Rect2:
	return Rect2(x, -(base_y + h), w, h)
