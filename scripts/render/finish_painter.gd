class_name FinishPainter
extends RefCounted
## Meta (estandarte y cartel "META"), portada de drawFinishLine (GameRenderer.kt:851-936). Espacio de vista.


static func draw(c: CanvasItem, finish: Vector2, cfg: GameConfig) -> void:
	var w := cfg.finish_width
	var h := cfg.finish_height
	var x := finish.x
	var top := -(finish.y + h)
	c.draw_colored_polygon(Shapes.ellipse(Rect2(x - w * 0.5, top, w * 2.4, h)), Color(Palette.GOLD_TRIM, 0.22))
	var pole := Rect2(x, top, maxf(w * 0.28, 8.0), h)
	c.draw_rect(pole, Palette.IRON_BRIGHT)
	c.draw_rect(pole, Palette.ORC_OUTLINE, false, 3.0)
	var flag := Vector2(w * 2.1, h * 0.38)
	var cell := Vector2(flag.x / 4.0, flag.y / 3.0)
	for row in 3:
		for col in 4:
			c.draw_rect(Rect2(Vector2(x + pole.size.x + col * cell.x, top + 6.0 + row * cell.y), cell),
				Palette.GOLD_BRIGHT if (row + col) % 2 == 0 else Palette.ORC_OUTLINE)
	var badge := Rect2(x - w * 2.3 * 0.2, top - 30.0 - 8.0, w * 2.3, 30.0)
	c.draw_rect(badge, Palette.PANEL_DARK)
	c.draw_rect(badge, Palette.GOLD_TRIM, false, 3.0)
	var font := ThemeDB.fallback_font
	c.draw_string(font, Vector2(badge.position.x, badge.get_center().y + 5.0), "META",
		HORIZONTAL_ALIGNMENT_CENTER, badge.size.x, 15, Palette.GOLD_BRIGHT)
