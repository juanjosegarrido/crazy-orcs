class_name SafeArea
extends RefCounted
## Márgenes del área segura (muescas, barras) en unidades del viewport.


## Izquierda, arriba, derecha y abajo, de píxeles de pantalla a unidades del viewport.
static func margins(screen_px: Vector2i, safe_px: Rect2i, viewport: Vector2) -> Vector4:
	if screen_px.x <= 0 or screen_px.y <= 0:
		return Vector4.ZERO
	var k := viewport / Vector2(screen_px)
	return Vector4(
		safe_px.position.x * k.x,
		safe_px.position.y * k.y,
		(screen_px.x - safe_px.end.x) * k.x,
		(screen_px.y - safe_px.end.y) * k.y)
