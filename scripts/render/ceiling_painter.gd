class_name CeilingPainter
extends RefCounted
## Techos con estalactitas, portado de drawCaveCeilingZones (GameRenderer.kt:477-557). Espacio de vista.

const STEP := 28.0
const ROCK_HEIGHT := 2000.0


static func draw(c: CanvasItem, ceilings: Array[CeilingData], from_x: float, to_x: float) -> void:
	for z: CeilingData in ceilings:
		if z.end_x < from_x or z.start_x > to_x:
			continue
		var left := maxf(z.start_x, from_x)
		var right := minf(z.end_x, to_x)
		var bottom := -z.ceiling_y
		var top := bottom - ROCK_HEIGHT
		var mid := bottom - 120.0
		c.draw_polygon(PackedVector2Array([Vector2(left, top), Vector2(right, top), Vector2(right, mid), Vector2(left, mid)]),
			PackedColorArray([Palette.CAVE_STONE_DEEP, Palette.CAVE_STONE_DEEP, Palette.CAVE_STONE_MID, Palette.CAVE_STONE_MID]))
		c.draw_polygon(PackedVector2Array([Vector2(left, mid), Vector2(right, mid), Vector2(right, bottom), Vector2(left, bottom)]),
			PackedColorArray([Palette.CAVE_STONE_MID, Palette.CAVE_STONE_MID, Palette.CAVE_STONE_TOP, Palette.CAVE_STONE_TOP]))
		# Estalactitas alineadas al mundo
		for i in range(floori(z.start_x / STEP), ceili(z.end_x / STEP)):
			var sx := i * STEP
			if sx + STEP < from_x or sx > to_x:
				continue
			var variation := 1.0 if i % 3 == 0 else (0.9 if i % 2 == 0 else 0.82)
			var tip := Vector2(sx + STEP * 0.5, bottom + z.stalactite_height * variation)
			c.draw_colored_polygon(PackedVector2Array([Vector2(sx, bottom - 2), tip, Vector2(tip.x, bottom - 2)]), Palette.ROCK_LIGHT)
			c.draw_colored_polygon(PackedVector2Array([Vector2(tip.x, bottom - 2), tip, Vector2(sx + STEP, bottom - 2)]), Palette.ROCK_DARK)
			c.draw_line(Vector2(sx + 2, bottom), tip, Color("7D8AA1", 0.45), 1.5)
		c.draw_line(Vector2(left, bottom), Vector2(right, bottom), Color("535E73"), 3.0)
