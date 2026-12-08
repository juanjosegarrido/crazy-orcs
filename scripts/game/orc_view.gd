class_name OrcView
extends Node2D
## Vista del Orco. Provisional (H2): rectángulo con el color de la Piel. En H4, OrcPainter.

var _skin_color := Color(0.29, 0.42, 0.2)
var _size := Vector2(44, 52)
var _dying := false


func show_avatar(model: OrcModelData, skin: SkinData) -> void:
	if skin != null:
		_skin_color = skin.base
	queue_redraw()


func update_pose(orc: OrcState, phase: RunSimulation.Phase, death_progress: float) -> void:
	_size = Vector2(orc.width, orc.height)
	position = WorldSpace.to_view(Vector2(orc.x, orc.y + orc.height))
	_dying = phase == RunSimulation.Phase.DYING
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _size), Color(0.85, 0.2, 0.2) if _dying else _skin_color)
