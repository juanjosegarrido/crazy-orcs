class_name LevelView
extends Node2D
## Vista del Nivel. Provisional (H2): formas simples. En H4 se dibuja con los painters de
## GameRenderer.kt sin cambiar esta interfaz (ADR 0007).

var _level: LevelData
var _world_id: StringName
var _view := Rect2()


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
	for s: TerrainSegmentData in _level.terrain:
		draw_colored_polygon(PackedVector2Array([
			WorldSpace.to_view(Vector2(s.start_x, s.start_y)), WorldSpace.to_view(Vector2(s.end_x, s.end_y)),
			WorldSpace.to_view(Vector2(s.end_x, -600)), WorldSpace.to_view(Vector2(s.start_x, -600))]),
			Color(0.28, 0.42, 0.14))
	if _level.terrain.is_empty():
		draw_rect(Rect2(-800, 0, _level.total_length + 2000, 600), Color(0.28, 0.42, 0.14))
	for p: PitData in _level.pits:
		draw_rect(WorldSpace.rect_to_view(p.x, p.base_y - p.depth, p.width, p.depth), Color(0.02, 0.02, 0.03))
		draw_rect(WorldSpace.rect_to_view(p.x, p.base_y - p.depth, p.width, p.spike_height), Color(0.62, 0.65, 0.7))
	for o: ObstacleData in _level.obstacles:
		draw_rect(WorldSpace.rect_to_view(o.x, o.y, o.width, o.height), Color(0.45, 0.28, 0.14))
	for c: CeilingData in _level.ceilings:
		draw_rect(WorldSpace.rect_to_view(c.start_x, c.ceiling_y - c.stalactite_height, c.end_x - c.start_x, 600),
			Color(0.13, 0.15, 0.2))
	draw_rect(WorldSpace.rect_to_view(_level.finish.x, _level.finish.y, 36, 150), Color(0.92, 0.82, 0.48))
