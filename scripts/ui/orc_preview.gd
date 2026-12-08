class_name OrcPreview
extends Control
## Vista previa estática del Avatar en menús (OrcPainter), manteniendo la proporción 44:52.

var _model: OrcModelData
var _skin: SkinData
var _pose := OrcPose.new()


func show_avatar(model: OrcModelData, skin: SkinData) -> void:
	_model = model
	_skin = skin
	queue_redraw()


func _draw() -> void:
	if _model == null or _skin == null:
		return
	var aspect := 44.0 / 52.0
	var h := minf(size.y, size.x / aspect) * 0.78
	var w := h * aspect
	OrcPainter.draw(self, _model, _skin, _pose, Rect2((size - Vector2(w, h)) * 0.5, Vector2(w, h)))
