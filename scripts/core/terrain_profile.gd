class_name TerrainProfile
extends RefCounted
# Coordenadas de mundo: Y hacia arriba (ADR 0003).
## Perfil del Terreno de un Nivel: altura del suelo y paredes de Escalón.

var _segments: Array[TerrainSegmentData]


func _init(segments: Array[TerrainSegmentData]) -> void:
	_segments = segments


func ground_height_at(x: float) -> float:
	if _segments.is_empty():
		return 0.0
	for s: TerrainSegmentData in _segments:
		if x >= s.start_x and x < s.end_x:
			return _height_in(s, x)
	if x < _segments[0].start_x:
		return _segments[0].start_y
	return _segments[-1].end_y


static func is_slope(s: TerrainSegmentData) -> bool:
	return absf(s.end_y - s.start_y) > 0.5


## ¿Choca el Orco de frente con la pared de un Escalón de más de 10 u?
func step_wall_hit(prev_y: float, next_x: float, next_y: float, orc_width: float) -> bool:
	var front := next_x + orc_width - 6.0
	var back := next_x + 6.0
	var min_y := minf(prev_y, next_y)
	for i in range(_segments.size() - 1):
		var left := _segments[i]
		var right := _segments[i + 1]
		if right.start_y - left.end_y <= 10.0:
			continue
		var step_x := right.start_x
		if front > step_x and back < step_x + 14.0 and min_y < right.start_y - 9.0:
			return true
	return false


static func _height_in(s: TerrainSegmentData, x: float) -> float:
	var span := s.end_x - s.start_x
	if span <= 0.0001:
		return s.end_y
	return lerpf(s.start_y, s.end_y, clampf((x - s.start_x) / span, 0.0, 1.0))
