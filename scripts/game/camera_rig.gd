class_name CameraRig
extends Camera2D
## Cámara de la Partida con el encuadre de Kotlin: Orco al 17 % del ancho y suelo de cámara
## al 81 % del alto, mostrando siempre 600 u de alto (docs/arquitectura.md §3).

const ORC_ANCHOR := 0.17
const GROUND_ANCHOR := 0.81

## Altura de cámara en mundo (Y hacia arriba): sigue a 0,68 × la altura del suelo.
var cam_y: float = 0.0


static func zoom_for(viewport: Vector2) -> float:
	return maxf(viewport.y / 600.0, 0.34)


static func center_for(orc_x: float, cam_y_world: float, viewport: Vector2) -> Vector2:
	var s := zoom_for(viewport)
	return Vector2(orc_x + (0.5 - ORC_ANCHOR) * viewport.x / s,
		-cam_y_world - (GROUND_ANCHOR - 0.5) * viewport.y / s)


func follow(orc_x: float, ground_y: float, dt: float) -> void:
	cam_y += (ground_y * 0.68 - cam_y) * clampf(dt * 6.0, 0.0, 1.0)
	_apply(orc_x)


func snap(orc_x: float, ground_y: float) -> void:
	cam_y = ground_y * 0.68
	_apply(orc_x)


func _apply(orc_x: float) -> void:
	if not is_inside_tree():
		return
	var vp := get_viewport_rect().size
	var s := zoom_for(vp)
	zoom = Vector2(s, s)
	position = center_for(orc_x, cam_y, vp)
