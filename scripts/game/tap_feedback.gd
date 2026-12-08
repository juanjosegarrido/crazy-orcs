class_name TapFeedback
extends Node2D
## Anillo dorado con flecha donde se toca para saltar (GameScreen.kt). Va en pantalla (capa de UI).

## dp de Kotlin → unidades del viewport (móvil de referencia de 1080 px y 420 dpi: 48 dp = 84 u).
const UNITS_PER_DP := 1.75
const GROW_MS := 220.0
const FADE_MS := 680.0

var _t_ms := FADE_MS


## (escala, alfa) del anillo a los `t_ms` milisegundos del toque. Curva de salida rápida (FastOutSlowIn).
static func curve(t_ms: float) -> Vector2:
	var grow := _ease_out(clampf(t_ms / GROW_MS, 0.0, 1.0))
	var fade := _ease_out(clampf(t_ms / FADE_MS, 0.0, 1.0))
	return Vector2(lerpf(0.82, 1.25, grow), lerpf(0.85, 0.0, fade))


static func _ease_out(t: float) -> float:
	return 1.0 - pow(1.0 - t, 3.0)


func show_at(screen_pos: Vector2) -> void:
	position = screen_pos
	_t_ms = 0.0
	visible = true
	queue_redraw()


func _process(delta: float) -> void:
	if _t_ms >= FADE_MS:
		return
	_t_ms += delta * 1000.0
	queue_redraw()


func _draw() -> void:
	var k := curve(_t_ms)
	var alpha := k.y
	if alpha <= 0.01:
		return
	var base := 38.0 * UNITS_PER_DP
	draw_circle(Vector2.ZERO, base * k.x * 1.18, Color(Palette.GOLD_TRIM, 0.25 * alpha))
	draw_circle(Vector2.ZERO, base, Color(Palette.PANEL_DARK, 0.45 * alpha))
	draw_arc(Vector2.ZERO, base, 0.0, TAU, 48, Color(Palette.GOLD_BRIGHT, 0.85 * alpha), 3.0 * UNITS_PER_DP, true)
	var s := 12.0 * UNITS_PER_DP
	draw_polyline(PackedVector2Array([Vector2(-s, s * 0.35), Vector2(0, -s * 0.65), Vector2(s, s * 0.35)]),
		Color(Palette.GOLD_BRIGHT, 0.9 * alpha), 3.5 * UNITS_PER_DP, true)
