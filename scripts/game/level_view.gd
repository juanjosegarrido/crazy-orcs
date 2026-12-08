class_name LevelView
extends Node2D
## Vista del Nivel (ADR 0007). Dibuja con los painters solo la parte visible bajo la cámara.

var _level: LevelData
var _world_id: StringName
var _view := Rect2()
var _config: GameConfig = GameConfig.new()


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
	for o: ObstacleData in _level.obstacles:
		if o.x + o.width >= r.x and o.x <= r.y:
			ObstaclePainter.draw(self, o)
	FinishPainter.draw(self, _level.finish, _config)
	CeilingPainter.draw(self, _level.ceilings, r.x, r.y)
