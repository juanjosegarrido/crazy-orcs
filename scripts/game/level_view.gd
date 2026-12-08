class_name LevelView
extends Node2D
## Vista del Nivel (ADR 0007). Dibuja con los painters solo la parte visible bajo la cámara.

var _level: LevelData
var _world_id: StringName
var _view := Rect2()


## Rango de x de mundo que hay que dibujar para una vista dada.
static func visible_range(view: Rect2, margin := 200.0) -> Vector2:
	return Vector2(view.position.x - margin, view.end.x + margin)


func show_level(level: LevelData, world_id: StringName) -> void:
	_level = level
	_world_id = world_id
	queue_redraw()


func follow(view_rect: Rect2) -> void:
	_view = view_rect
	queue_redraw()


func _draw() -> void:
	if _level == null:
		return
	var r := visible_range(_view) if _view.size.x > 0.0 else Vector2(-INF, INF)
	TerrainPainter.draw(self, _level, r.x, r.y, _world_id)
	# Provisional hasta la Tarea 20: Obstáculos, Techos y Meta como rectángulos.
	for o: ObstacleData in _level.obstacles:
		draw_rect(WorldSpace.rect_to_view(o.x, o.y, o.width, o.height), Color(0.45, 0.28, 0.14))
	for c: CeilingData in _level.ceilings:
		draw_rect(WorldSpace.rect_to_view(c.start_x, c.ceiling_y - c.stalactite_height, c.end_x - c.start_x, 600),
			Color(0.13, 0.15, 0.2))
	draw_rect(WorldSpace.rect_to_view(_level.finish.x, _level.finish.y, 36, 150), Color(0.92, 0.82, 0.48))
