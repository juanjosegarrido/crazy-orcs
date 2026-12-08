class_name BackdropPainter
extends RefCounted
## Fondo con parallax, portado de drawDarkFantasyBackground (GameRenderer.kt:109-270).
## Se dibuja en PANTALLA (CanvasLayer detrás del mundo), como en Kotlin:
## `cam_x_px` = x de la cámara × escala y `ground_top_y` = altura en pantalla del suelo de cámara.


static func draw(c: CanvasItem, world_id: StringName, screen: Vector2, cam_x_px: float, ground_top_y: float) -> void:
	if world_id == &"cuevas":
		_draw_caves(c, screen, cam_x_px, ground_top_y)
	else:
		_draw_toxic(c, screen, cam_x_px, ground_top_y)


static func _vgradient(c: CanvasItem, rect: Rect2, colors: Array) -> void:
	var bands := colors.size() - 1
	for i in bands:
		var y0 := rect.position.y + rect.size.y * i / bands
		var y1 := rect.position.y + rect.size.y * (i + 1) / bands
		c.draw_polygon(PackedVector2Array([Vector2(rect.position.x, y0), Vector2(rect.end.x, y0),
			Vector2(rect.end.x, y1), Vector2(rect.position.x, y1)]),
			PackedColorArray([colors[i], colors[i], colors[i + 1], colors[i + 1]]))


static func _draw_toxic(c: CanvasItem, screen: Vector2, cam_x: float, ground: float) -> void:
	_vgradient(c, Rect2(0, 0, screen.x, ground), [Palette.TOXIC_SKY_TOP, Palette.TOXIC_SKY_MID, Palette.TOXIC_SKY_HORIZON])
	# Luna pálida velada por bruma tóxica
	var moon := Vector2(screen.x * 0.78 - fmod(cam_x * 0.02, 120.0), screen.y * 0.22)
	var r := screen.y * 0.28
	for i in 32:
		var t := float(i) / 32.0
		c.draw_circle(moon, r * (1.0 - t), Color("B8C98A", 0.12 * t * t))
	c.draw_circle(moon, screen.y * 0.065, Color(Color("B7C4A1"), 0.65))
	# Ruinas lejanas
	var period := 300.0
	var mx := -fmod(cam_x * 0.22, period) - period
	var pts := PackedVector2Array([Vector2(mx, ground)])
	var idx := 0
	while mx < screen.x + period:
		var h := 75.0 + float((idx * 37) % 60)
		pts.append_array([Vector2(mx + period * 0.25, ground - h * 0.7), Vector2(mx + period * 0.35, ground - h),
			Vector2(mx + period * 0.48, ground - h * 0.92), Vector2(mx + period * 0.65, ground - h * 0.45), Vector2(mx + period, ground)])
		mx += period
		idx += 1
	c.draw_colored_polygon(pts, Palette.RUIN_FAR)
	# Cordilleras cercanas
	var near := 220.0
	var rx := -fmod(cam_x * 0.42, near) - near
	pts = PackedVector2Array([Vector2(rx, ground)])
	idx = 0
	while rx < screen.x + near:
		var h := 42.0 + float((idx * 29) % 36)
		pts.append_array([Vector2(rx + near * 0.35, ground - h), Vector2(rx + near * 0.65, ground - h * 0.65), Vector2(rx + near, ground)])
		rx += near
		idx += 1
	c.draw_colored_polygon(pts, Palette.RUIN_NEAR)
	# Niebla tóxica baja y esporas
	_vgradient(c, Rect2(0, ground - screen.y * 0.2, screen.x, screen.y * 0.2), [Color(Palette.TOXIC_MIST, 0.0), Color(Palette.TOXIC_MIST, 0.28)])
	var spacing := 130.0
	var sx := -fmod(cam_x * 0.16, spacing)
	var s_idx := 0
	var span := maxi(int(ground * 0.65), 1)
	while sx < screen.x + spacing:
		c.draw_circle(Vector2(sx, 40.0 + float((s_idx * 67) % span)), 2.0 + float(s_idx % 3), Color(Palette.SPORE_EMBER, 0.35))
		sx += spacing
		s_idx += 1


static func _draw_caves(c: CanvasItem, screen: Vector2, cam_x: float, ground: float) -> void:
	_vgradient(c, Rect2(0, 0, screen.x, ground), [Palette.CAVE_SKY_TOP, Palette.CAVE_SKY_MID, Palette.CAVE_SKY_HORIZON])
	var period := 260.0
	var px := -fmod(cam_x * 0.28, period) - period
	var idx := 0
	while px < screen.x + period:
		c.draw_rect(Rect2(px + 40.0, 0, 48.0 + float(idx % 3) * 18.0, ground), Palette.CAVE_PILLAR_FAR)
		if idx % 2 == 0:
			c.draw_line(Vector2(px + 54.0, ground * 0.35), Vector2(px + 66.0, ground * 0.62), Color(Palette.CAVE_CRYSTAL_GLOW, 0.25), 3.0)
		px += period
		idx += 1
	var near := 340.0
	var nx := -fmod(cam_x * 0.48, near) - near
	idx = 0
	while nx < screen.x + near:
		c.draw_rect(Rect2(nx + 120.0, 0, 34.0 + float(idx % 2) * 16.0, ground), Color(Palette.CAVE_PILLAR_NEAR, 0.72))
		nx += near
		idx += 1
