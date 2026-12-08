class_name LivesView
extends Control
## Vidas como cabezas del Avatar (GameScreen.kt), dibujadas con OrcPainter.draw_head.

const HEAD := 42.0  # 24 dp
const GAP := 7.0

var lives: int = 0
var _model: OrcModelData
var _skin: SkinData


func show_avatar(model: OrcModelData, skin: SkinData) -> void:
	_model = model
	_skin = skin
	queue_redraw()


func set_lives(n: int) -> void:
	lives = n
	custom_minimum_size = Vector2(maxf(n, 1) * (HEAD + GAP) - GAP, HEAD)
	queue_redraw()


func _draw() -> void:
	if _model == null:
		return
	var y := (size.y - HEAD) * 0.5
	for i in lives:
		OrcPainter.draw_head(self, _model, _skin, Rect2(i * (HEAD + GAP), y, HEAD, HEAD))
