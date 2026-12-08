class_name ObstaclePainter
extends RefCounted
## Obstáculos de cada Mundo, portados de drawBiomeObstacle y sus variantes (GameRenderer.kt:613-846).
## Espacio de vista; las formas van en coordenadas relativas (0..1) dentro del rectángulo del Obstáculo.


static func draw(c: CanvasItem, o: ObstacleData) -> void:
	var r := WorldSpace.rect_to_view(o.x, o.y, o.width, o.height)
	match o.visual:
		ObstacleData.Visual.CUT_LOG:
			_cut_log(c, r)
		ObstacleData.Visual.MOSSY_STONE:
			_mossy_stone(c, r)
		ObstacleData.Visual.CAVE_BOULDER:
			_cave_boulder(c, r)
		ObstacleData.Visual.STALAGMITE:
			_stalagmite(c, r)


static func _cut_log(c: CanvasItem, r: Rect2) -> void:
	var band := minf(r.size.y * 0.22, r.size.x * 0.48) / r.size.y  # alto de la banda de corte, relativo
	var body := Shapes.rel(r, [Vector2(0.05, 1), Vector2(0.08, band * 0.55), Vector2(0.92, band * 0.55), Vector2(0.96, 1)])
	c.draw_colored_polygon(body, Color("5D3A21"))
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.56, band * 0.55), Vector2(0.92, band * 0.55), Vector2(0.96, 1), Vector2(0.58, 1)]), Color("3E2616"))
	for rx: float in [0.24, 0.44, 0.72]:
		c.draw_line(r.position + Vector2(r.size.x * rx, r.size.y * band * 0.9),
			r.position + Vector2(r.size.x * (rx - 0.02), r.size.y - 4.0),
			Color("784E30") if rx < 0.5 else Color("28170C"), 2.6)
	var band_h := band * r.size.y
	c.draw_colored_polygon(Shapes.ellipse(Rect2(r.position + Vector2(r.size.x * 0.06, 0), Vector2(r.size.x * 0.88, band_h))), Color("3E2616"))
	c.draw_colored_polygon(Shapes.ellipse(Rect2(r.position + Vector2(r.size.x * 0.12, band_h * 0.12), Vector2(r.size.x * 0.76, band_h * 0.76))), Color("D6A86E"))
	Shapes.outline(c, Shapes.ellipse(Rect2(r.position + Vector2(r.size.x * 0.26, band_h * 0.27), Vector2(r.size.x * 0.48, band_h * 0.46))), Color("9C6635"), 1.8)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.05, 1), Vector2(0.08, 0.8), Vector2(0.34, 0.9), Vector2(0.48, 1)]), Palette.TOXIC_CRUST)
	Shapes.outline(c, body, Palette.ORC_OUTLINE, 2.8)


static func _mossy_stone(c: CanvasItem, r: Rect2) -> void:
	var main := Shapes.rel(r, [Vector2(0.03, 1), Vector2(0, 0.42), Vector2(0.22, 0.08), Vector2(0.62, 0), Vector2(0.94, 0.24), Vector2(1, 1)])
	c.draw_colored_polygon(main, Palette.ROCK_MID)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.58, 0), Vector2(0.94, 0.24), Vector2(1, 1), Vector2(0.52, 1)]), Palette.ROCK_DARK)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0, 0.42), Vector2(0.22, 0.08), Vector2(0.62, 0), Vector2(0.42, 0.46)]), Color(Palette.ROCK_LIGHT, 0.65))
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.14, 0.16), Vector2(0.22, 0.08), Vector2(0.62, 0), Vector2(0.91, 0.22),
		Vector2(0.8, 0.34), Vector2(0.56, 0.23), Vector2(0.36, 0.36), Vector2(0.18, 0.28)]), Palette.TOXIC_CRUST)
	c.draw_line(r.position + Vector2(r.size.x * 0.24, r.size.y * 0.08), r.position + Vector2(r.size.x * 0.61, 2), Palette.TOXIC_CRUST_HIGHLIGHT, 2.6)
	Shapes.outline(c, main, Palette.ORC_OUTLINE, 2.8)


static func _cave_boulder(c: CanvasItem, r: Rect2) -> void:
	var main := Shapes.rel(r, [Vector2(0.02, 1), Vector2(0, 0.48), Vector2(0.16, 0.14), Vector2(0.54, 0), Vector2(0.88, 0.18), Vector2(1, 0.56), Vector2(0.96, 1)])
	c.draw_colored_polygon(main, Palette.CAVE_STONE_MID)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.54, 0), Vector2(0.88, 0.18), Vector2(1, 0.56), Vector2(0.96, 1), Vector2(0.46, 1)]), Palette.CAVE_STONE_DEEP)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.06, 0.44), Vector2(0.16, 0.14), Vector2(0.54, 0), Vector2(0.38, 0.42)]), Color(Palette.CAVE_STONE_TOP, 0.85))
	Shapes.outline(c, main, Palette.ORC_OUTLINE, 2.8)
	c.draw_line(r.position + r.size * Vector2(0.28, 0.22), r.position + r.size * Vector2(0.44, 0.58), Color(Palette.CAVE_CRYSTAL_GLOW, 0.85), 2.4)


static func _stalagmite(c: CanvasItem, r: Rect2) -> void:
	var spire := Shapes.rel(r, [Vector2(0.08, 1), Vector2(0.26, 0.34), Vector2(0.46, 0), Vector2(0.68, 0.38), Vector2(0.84, 1)])
	c.draw_colored_polygon(spire, Palette.CAVE_STONE_TOP)
	c.draw_colored_polygon(Shapes.rel(r, [Vector2(0.46, 0), Vector2(0.68, 0.38), Vector2(0.84, 1), Vector2(0.44, 1)]), Palette.CAVE_STONE_DEEP)
	var side := Shapes.rel(r, [Vector2(0.58, 1), Vector2(0.78, 0.3), Vector2(1, 1)])
	c.draw_colored_polygon(side, Palette.CAVE_STONE_MID)
	c.draw_line(r.position + r.size * Vector2(0.28, 0.36), r.position + Vector2(r.size.x * 0.46, 2), Color(Palette.CAVE_CRYSTAL_GLOW, 0.9), 2.4)
	Shapes.outline(c, spire, Palette.ORC_OUTLINE, 2.6)
	Shapes.outline(c, side, Palette.ORC_OUTLINE, 2.2)
