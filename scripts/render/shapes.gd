class_name Shapes
extends RefCounted
## Utilidades de dibujo que Compose tiene y CanvasItem no (óvalos, polígonos con borde).


static func ellipse(rect: Rect2, points := 28) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var c := rect.get_center()
	var r := rect.size * 0.5
	for i in points:
		var a := TAU * i / points
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


static func outline(c: CanvasItem, pts: PackedVector2Array, color: Color, width: float) -> void:
	var closed := pts.duplicate()
	closed.append(pts[0])
	c.draw_polyline(closed, color, width, true)


## Puntos relativos (0..1) dentro de un rectángulo → puntos absolutos.
static func rel(rect: Rect2, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in pts:
		out.append(rect.position + p * rect.size)
	return out


static func round_rect(rect: Rect2, radius: float, corner_points := 5) -> PackedVector2Array:
	var r := minf(radius, minf(rect.size.x, rect.size.y) * 0.5)
	var pts := PackedVector2Array()
	var centers := [rect.position + Vector2(rect.size.x - r, r), rect.end - Vector2(r, r),
		rect.position + Vector2(r, rect.size.y - r), rect.position + Vector2(r, r)]
	for k in 4:
		for i in corner_points + 1:
			var a := -PI * 0.5 + PI * 0.5 * k + PI * 0.5 * i / corner_points
			pts.append(centers[k] + Vector2(cos(a), sin(a)) * r)
	return pts
