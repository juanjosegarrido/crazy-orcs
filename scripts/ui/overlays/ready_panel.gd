extends Overlay
## Preparado: Avatar y Nivel, cómo se salta y botón Start.

signal start_pressed

var _title: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel(false)
	_title = _label("", &"CardTitle")
	_label("Toca la mitad derecha de la pantalla para saltar / doble salto", &"MutedLabel")
	_buttons([["Start", &"StartButton", start_pressed]])


func show_for(model_name: String, level_name: String) -> void:
	_title.text = "%s • %s" % [model_name, level_name]
