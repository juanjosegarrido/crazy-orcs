class_name LevelFactory
extends RefCounted
## Ayudante de test: construye LevelData en código (niveles de los tests de Kotlin).


static func level(total_length: float, finish_x: float, finish_y := 0.0) -> LevelData:
	var l := LevelData.new()
	l.total_length = total_length
	l.finish = Vector2(finish_x, finish_y)
	return l


static func seg(sx: float, ex: float, sy: float, ey: float) -> TerrainSegmentData:
	var s := TerrainSegmentData.new()
	s.start_x = sx
	s.end_x = ex
	s.start_y = sy
	s.end_y = ey
	return s


static func obstacle(x: float, w: float, h: float, y := 0.0, visual := ObstacleData.Visual.CUT_LOG) -> ObstacleData:
	var o := ObstacleData.new()
	o.x = x
	o.y = y
	o.width = w
	o.height = h
	o.visual = visual
	return o


static func pit(x: float, w: float, is_long := false, base_y := 0.0) -> PitData:
	var p := PitData.new()
	p.x = x
	p.width = w
	p.is_long = is_long
	p.base_y = base_y
	return p


static func ceiling(sx: float, ex: float, cy: float, h := 30.0) -> CeilingData:
	var c := CeilingData.new()
	c.start_x = sx
	c.end_x = ex
	c.ceiling_y = cy
	c.stalactite_height = h
	return c
