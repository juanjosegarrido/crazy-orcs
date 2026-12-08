class_name OrcPainter
extends RefCounted
## Dibujo del Orco, portado de drawFierceOrc y drawOrcHeadIcon (GameRenderer.kt:941-1387).
## Coordenadas: rectángulo del Orco en espacio de vista (Y hacia abajo).


## Colores de un Avatar: los de la Piel y el Modelo, más los fijos del equipo (CrazyOrcPalette).
static func colors(model: OrcModelData, skin: SkinData) -> Dictionary:
	return {
		"skin": skin.base, "shadow": skin.shadow, "highlight": skin.highlight,
		"war_paint": model.war_paint, "eye": model.eye,
		"outline": Palette.ORC_OUTLINE, "leather": Palette.ORC_LEATHER, "leather_light": Palette.ORC_LEATHER_LIGHT,
		"iron": Palette.ORC_IRON, "tusk": Palette.ORC_TUSK, "sclera": Palette.ORC_EYE_SCLERA, "scar": Palette.ORC_SCAR,
	}


static func draw(c: CanvasItem, model: OrcModelData, skin: SkinData, pose: OrcPose, rect: Rect2) -> void:
	var col := colors(model, skin)
	var dying := pose.kind == OrcPose.Kind.DEATH
	var grounded := pose.kind == OrcPose.Kind.RUN
	var w := rect.size.x
	var h := rect.size.y
	var left := rect.position.x
	var bob := absf(sin(pose.anim_time * 14.0)) * h * 0.05 if grounded else 0.0
	var rotation_deg := 0.0
	if dying:
		rotation_deg = fmod(pose.death_progress * 720.0, 360.0)
	elif pose.double_jump:
		rotation_deg = fmod(pose.anim_time * 540.0, 360.0)
	var center := Vector2(left + w * 0.5, rect.position.y + h * 0.5 - bob)
	var alpha := clampf(1.0 - pose.death_progress * 0.65, 0.25, 1.0) if dying else 1.0
	var skin_now: Color = Palette.CRIMSON_DANGER if dying and int(pose.death_progress * 12.0) % 2 == 0 else col.skin
	var a := func(color: Color, k := 1.0) -> Color: return Color(color, color.a * alpha * k)

	if dying:  # estallido carmesí
		var burst := w * (0.5 + pose.death_progress * 1.15)
		for i in 6:
			var ang := deg_to_rad(i * 60.0)
			c.draw_circle(center + Vector2(cos(ang), sin(ang)) * burst, w * 0.12 * (1.0 - pose.death_progress * 0.5),
				Color(Palette.CRIMSON_DANGER, clampf(1.0 - pose.death_progress, 0.0, 1.0)))

	c.draw_set_transform(center, deg_to_rad(rotation_deg), Vector2.ONE)
	var o := -center  # todo lo de abajo se dibuja relativo al centro de giro
	var top := rect.position.y - bob
	var p := func(x: float, y: float) -> Vector2: return o + Vector2(left + w * x, top + h * y)

	if pose.double_jump and not dying:
		c.draw_circle(Vector2.ZERO, w * 0.72, Color(col.eye, 0.25))
	# Piernas con botas
	var swing := sin(pose.anim_time * 18.0) * w * 0.11 if grounded else w * 0.07
	c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.2, 0.72) + Vector2(swing, 0), Vector2(w * 0.24, h * 0.28)), 4.0), a.call(col.leather))
	c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.56, 0.72) - Vector2(swing, 0), Vector2(w * 0.24, h * 0.28)), 4.0), a.call(col.leather))
	# Torso, cinturón y hebilla
	var torso_y := 0.44
	var torso_h := 0.34
	c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.12, torso_y), Vector2(w * 0.76, h * torso_h)), w * 0.18), a.call(col.shadow))
	c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.14, torso_y + torso_h * 0.38), Vector2(w * 0.72, h * torso_h * 0.56)), 4.0), a.call(col.leather))
	c.draw_rect(Rect2(p.call(0.42, torso_y + torso_h * 0.48), Vector2(w * 0.16, h * torso_h * 0.26)), a.call(Palette.IRON_BRIGHT))
	# Hombreras según el Modelo
	c.draw_colored_polygon(Shapes.ellipse(Rect2(p.call(0.02, torso_y - 0.04), Vector2(w * 0.32, h * 0.2))), a.call(col.iron))
	if model.id in [&"grimjaw", &"vorgath"]:
		c.draw_colored_polygon(PackedVector2Array([p.call(0.1, torso_y), p.call(0.02, torso_y - 0.12), p.call(0.22, torso_y - 0.02)]), a.call(Palette.IRON_BRIGHT))
	if model.id == &"vorgath":
		c.draw_colored_polygon(Shapes.ellipse(Rect2(p.call(0.66, torso_y - 0.04), Vector2(w * 0.32, h * 0.2))), a.call(col.iron))
		c.draw_colored_polygon(PackedVector2Array([p.call(0.9, torso_y), p.call(0.98, torso_y - 0.12), p.call(0.78, torso_y - 0.02)]), a.call(Palette.IRON_BRIGHT))
	elif model.id == &"drekthar":
		c.draw_circle(p.call(0.16, torso_y + 0.04), w * 0.07, a.call(col.tusk))
	# Orejas
	c.draw_colored_polygon(PackedVector2Array([p.call(0.18, 0.22), p.call(-0.1, 0.1), p.call(0.16, 0.34)]), a.call(col.shadow))
	c.draw_colored_polygon(PackedVector2Array([p.call(0.82, 0.22), p.call(1.1, 0.1), p.call(0.84, 0.34)]), a.call(col.shadow))
	if model.id == &"kragor":
		c.draw_circle(p.call(0.96, 0.25), w * 0.045, a.call(Palette.GOLD_BRIGHT))
	# Cabeza
	var head := Rect2(p.call(0.14, 0.04), Vector2(w * 0.72, h * 0.48))
	var hp := func(x: float, y: float) -> Vector2: return head.position + head.size * Vector2(x, y)
	c.draw_colored_polygon(Shapes.round_rect(head, w * 0.18), a.call(skin_now))
	c.draw_colored_polygon(Shapes.round_rect(Rect2(hp.call(0.06, 0.55), head.size * Vector2(0.88, 0.42)), w * 0.12), a.call(col.shadow, 0.55))
	c.draw_colored_polygon(Shapes.ellipse(Rect2(hp.call(0.2, 0.08), head.size * Vector2(0.6, 0.22))), a.call(col.highlight, 0.5))
	Shapes.outline(c, Shapes.round_rect(head, w * 0.18), a.call(col.outline), 2.5)
	match model.id:
		&"grimjaw":
			c.draw_rect(Rect2(hp.call(0.1, 0.18), head.size * Vector2(0.8, 0.13)), a.call(col.war_paint, 0.85))
			c.draw_line(hp.call(0.24, 0.24), hp.call(0.36, 0.58), a.call(col.scar), 2.2)
		&"kragor":
			c.draw_colored_polygon(PackedVector2Array([hp.call(0.05, 0.14), hp.call(-0.24, 0.02), hp.call(-0.12, 0.26)]), a.call(col.leather))
			c.draw_colored_polygon(Shapes.round_rect(Rect2(hp.call(0, -0.04), head.size * Vector2(1, 0.28)), w * 0.12), a.call(col.leather))
		&"drekthar":
			c.draw_colored_polygon(PackedVector2Array([hp.call(0.2, 0.08), hp.call(0.06, -0.28), hp.call(0.32, 0.06)]), a.call(col.tusk))
			c.draw_colored_polygon(PackedVector2Array([hp.call(0.8, 0.08), hp.call(0.94, -0.28), hp.call(0.68, 0.06)]), a.call(col.tusk))
			c.draw_line(hp.call(0.24, 0.56), hp.call(0.16, 0.72), a.call(col.war_paint, 0.9), 2.6)
			c.draw_line(hp.call(0.76, 0.56), hp.call(0.84, 0.72), a.call(col.war_paint, 0.9), 2.6)
		&"vorgath":
			c.draw_colored_polygon(Shapes.round_rect(Rect2(hp.call(-0.03, -0.06), head.size * Vector2(1.06, 0.36)), w * 0.14), a.call(col.iron))
			c.draw_circle(hp.call(0.16, 0.1), w * 0.03, a.call(Palette.IRON_BRIGHT))
			c.draw_circle(hp.call(0.84, 0.1), w * 0.03, a.call(Palette.IRON_BRIGHT))
	# Ojos (parche si es Kragor) y cejas en V
	var eye_y := 0.45
	if model.id == &"kragor":
		c.draw_line(hp.call(0.08, 0.26), hp.call(0.9, 0.64), a.call(col.outline), 2.6)
		c.draw_circle(hp.call(0.36, eye_y), w * 0.105, a.call(col.outline))
	else:
		c.draw_circle(hp.call(0.35, eye_y), w * 0.065, a.call(col.eye))
	c.draw_circle(hp.call(0.72, eye_y), w * 0.065, a.call(col.eye))
	c.draw_line(hp.call(0.2, eye_y - 0.14), hp.call(0.48, eye_y - 0.04), a.call(col.outline), 3.0)
	c.draw_line(hp.call(0.86, eye_y - 0.14), hp.call(0.56, eye_y - 0.04), a.call(col.outline), 3.0)
	# Boca y colmillos
	var mouth: Vector2 = hp.call(0, 0.8)
	c.draw_line(hp.call(0.18, 0.8), hp.call(0.86, 0.8), a.call(col.outline), 2.5)
	for tusk: Array in [[0.22, 0.28, 0.36, 0.3], [0.68, 0.78, 0.84, 0.32]]:
		var pts := PackedVector2Array([Vector2(hp.call(tusk[0], 0).x, mouth.y + 2), Vector2(hp.call(tusk[1], 0).x, mouth.y - head.size.y * tusk[3]),
			Vector2(hp.call(tusk[2], 0).x, mouth.y + 2)])
		c.draw_colored_polygon(pts, a.call(col.tusk))
		Shapes.outline(c, pts, a.call(col.outline), 1.5)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func draw_head(c: CanvasItem, model: OrcModelData, skin: SkinData, rect: Rect2) -> void:
	var col := colors(model, skin)
	var s := rect.size.x
	var p := func(x: float, y: float) -> Vector2: return rect.position + Vector2(s * x, s * y)
	c.draw_colored_polygon(PackedVector2Array([p.call(0.18, 0.38), p.call(0, 0.2), p.call(0.18, 0.56)]), col.shadow)
	c.draw_colored_polygon(PackedVector2Array([p.call(0.82, 0.38), p.call(1, 0.2), p.call(0.82, 0.56)]), col.shadow)
	var face := Shapes.round_rect(Rect2(p.call(0.14, 0.14), Vector2(s * 0.72, s * 0.74)), s * 0.18)
	c.draw_colored_polygon(face, col.skin)
	Shapes.outline(c, face, col.outline, 1.8)
	match model.id:
		&"grimjaw":
			c.draw_rect(Rect2(p.call(0.2, 0.26), Vector2(s * 0.6, s * 0.1)), col.war_paint)
		&"kragor":
			c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.14, 0.12), Vector2(s * 0.72, s * 0.2)), s * 0.1), col.leather)
		&"drekthar":
			c.draw_colored_polygon(PackedVector2Array([p.call(0.24, 0.18), p.call(0.14, 0), p.call(0.34, 0.18)]), col.tusk)
			c.draw_colored_polygon(PackedVector2Array([p.call(0.76, 0.18), p.call(0.86, 0), p.call(0.66, 0.18)]), col.tusk)
		&"vorgath":
			c.draw_colored_polygon(Shapes.round_rect(Rect2(p.call(0.12, 0.12), Vector2(s * 0.76, s * 0.26)), s * 0.12), col.iron)
	if model.id == &"kragor":
		c.draw_circle(p.call(0.38, 0.48), s * 0.095, col.outline)
	else:
		c.draw_circle(p.call(0.38, 0.48), s * 0.065, col.eye)
	c.draw_circle(p.call(0.64, 0.48), s * 0.065, col.eye)
	c.draw_colored_polygon(PackedVector2Array([p.call(0.28, 0.78), p.call(0.34, 0.58), p.call(0.4, 0.78)]), col.tusk)
	c.draw_colored_polygon(PackedVector2Array([p.call(0.6, 0.78), p.call(0.66, 0.58), p.call(0.72, 0.78)]), col.tusk)
