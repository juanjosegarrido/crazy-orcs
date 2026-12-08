class_name BackdropView
extends Node2D
## Fondo con parallax en pantalla (CanvasLayer detrás del mundo), como en Kotlin.

var _world_id: StringName = &"tierras_toxicas"
var _cam_x_px := 0.0
var _ground_top_y := 583.0


func show_world(world_id: StringName) -> void:
	_world_id = world_id
	queue_redraw()


## `cam_x` y `cam_y` en mundo (Y hacia arriba), como CameraRig.
func update_camera(cam_x: float, cam_y: float) -> void:
	var screen := get_viewport_rect().size
	var s := CameraRig.zoom_for(screen)
	_cam_x_px = cam_x * s
	_ground_top_y = screen.y * CameraRig.GROUND_ANCHOR + cam_y * s
	queue_redraw()


func _draw() -> void:
	BackdropPainter.draw(self, _world_id, get_viewport_rect().size, _cam_x_px, _ground_top_y)
