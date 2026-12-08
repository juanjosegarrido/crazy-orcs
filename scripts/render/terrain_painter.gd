class_name TerrainPainter
extends RefCounted
## Terreno, paredes de Escalón y Fosos, portado de drawTexturedGroundWithPits (GameRenderer.kt:275-472).
## Espacio de vista (WorldSpace): 1 u de mundo = 1 px de Kotlin a escala 1.

const DEPTH := 2000.0  # hasta dónde baja el relleno del suelo


static func draw(c: CanvasItem, level: LevelData, from_x: float, to_x: float, world_id: StringName) -> void:
	var cave := world_id == &"cuevas"
	var earth: Array = [Palette.TOXIC_EARTH_TOP, Palette.TOXIC_EARTH_MID, Palette.TOXIC_EARTH_DEEP]
	if cave:
		earth = [Palette.CAVE_STONE_TOP, Palette.CAVE_STONE_MID, Palette.CAVE_STONE_DEEP]
	var crust := Palette.CAVE_STONE_TOP if cave else Palette.TOXIC_CRUST
	var crust_hi := Color("5C6880") if cave else Palette.TOXIC_CRUST_HIGHLIGHT
	var segs := level.terrain
	if segs.is_empty():
		var flat := TerrainSegmentData.new()
		flat.start_x = -2000.0
		flat.end_x = 50000.0
		segs = [flat]
	for i in segs.size():
		var s := segs[i]
		var left := segment_left(i, s, from_x)
		if s.end_x < from_x or left > to_x:
			continue
		var a := WorldSpace.to_view(Vector2(left, s.start_y))
		var b := WorldSpace.to_view(Vector2(s.end_x, s.end_y))
		var top := minf(a.y, b.y)
		var mid := top + 160.0
		c.draw_polygon(PackedVector2Array([a, b, Vector2(b.x, mid), Vector2(a.x, mid)]),
			PackedColorArray([earth[0], earth[0], earth[1], earth[1]]))
		c.draw_polygon(PackedVector2Array([Vector2(a.x, mid), Vector2(b.x, mid), Vector2(b.x, top + DEPTH), Vector2(a.x, top + DEPTH)]),
			PackedColorArray([earth[1], earth[1], earth[2], earth[2]]))
		c.draw_colored_polygon(PackedVector2Array([a, b, b + Vector2(0, 11), a + Vector2(0, 11)]), crust)
		c.draw_line(a + Vector2(0, 1.5), b + Vector2(0, 1.5), crust_hi, 2.6)
	# Paredes de Escalón (subida) y bordes de Caída (bajada)
	for i in segs.size() - 1:
		var l := segs[i]
		var r := segs[i + 1]
		var delta := r.start_y - l.end_y
		if absf(delta) <= 8.0 or r.start_x < from_x or r.start_x > to_x:
			continue
		var top_y := -maxf(l.end_y, r.start_y)
		var bottom_y := -minf(l.end_y, r.start_y)
		if delta > 0.0:
			c.draw_rect(Rect2(r.start_x, top_y, 9.0, bottom_y - top_y), Palette.ROCK_DARK)
			c.draw_line(Vector2(r.start_x, top_y), Vector2(r.start_x, bottom_y), Palette.GOLD_TRIM, 3.0)
		else:
			c.draw_line(Vector2(r.start_x, top_y), Vector2(r.start_x, bottom_y), Palette.ORC_OUTLINE, 3.0)
	for p: PitData in level.pits:
		if p.x + p.width >= from_x and p.x <= to_x:
			_draw_pit(c, p)


static func _draw_pit(c: CanvasItem, p: PitData) -> void:
	var top := -p.base_y
	var bottom := top + p.depth
	c.draw_polygon(PackedVector2Array([Vector2(p.x, top), Vector2(p.x + p.width, top), Vector2(p.x + p.width, bottom), Vector2(p.x, bottom)]),
		PackedColorArray([Palette.PIT_WALL, Palette.PIT_WALL, Palette.PIT_VOID, Palette.PIT_VOID]))
	var wall := 8.0
	c.draw_rect(Rect2(p.x, top, wall, p.depth), Palette.ROCK_MID)
	c.draw_rect(Rect2(p.x + p.width - wall, top, wall, p.depth), Palette.ROCK_DARK)
	c.draw_line(Vector2(p.x, top), Vector2(p.x, bottom), Palette.RUST_ACCENT, 2.5)
	c.draw_line(Vector2(p.x + p.width, top), Vector2(p.x + p.width, bottom), Palette.RUST_ACCENT, 2.5)
	var inner_left := p.x + wall * 0.5
	var inner_w := maxf(p.width - wall, 12.0)
	var count := maxi(int(inner_w / 18.0), 3)
	var w := inner_w / count
	var tip_y := bottom - p.spike_height
	for i in count:
		var base_x := inner_left + i * w
		var tip_x := base_x + w * 0.5
		c.draw_colored_polygon(PackedVector2Array([Vector2(base_x, bottom), Vector2(tip_x, tip_y), Vector2(tip_x, bottom)]), Palette.IRON_BRIGHT)
		c.draw_colored_polygon(PackedVector2Array([Vector2(tip_x, bottom), Vector2(tip_x, tip_y), Vector2(base_x + w, bottom)]), Palette.IRON_DARK)
		c.draw_colored_polygon(PackedVector2Array([Vector2(tip_x - w * 0.14, tip_y + p.spike_height * 0.28), Vector2(tip_x, tip_y),
			Vector2(tip_x + w * 0.14, tip_y + p.spike_height * 0.28)]), Palette.CRIMSON_DANGER)


## Borde izquierdo con el que se dibuja un Tramo: el primero se estira hasta el borde visible.
static func segment_left(index: int, s: TerrainSegmentData, from_x: float) -> float:
	if index != 0:
		return s.start_x
	return minf(s.start_x, from_x) if is_finite(from_x) else s.start_x - 2000.0
