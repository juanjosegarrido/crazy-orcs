extends Overlay
## Nivel superado: "¡NIVEL SUPERADO!", "{Modelo} ha superado {Nivel}." y sus botones.

signal next_pressed
signal retry_pressed
signal levels_pressed

var _text: Label
var _next: Button


func _ready() -> void:
	_panel()
	_label("¡NIVEL SUPERADO!", &"TitleLabel")
	_text = _label("")
	var row := _buttons([["Siguiente Nivel", &"ActionButton", next_pressed], ["Reintentar", &"ChoiceButton", retry_pressed],
		["Niveles", &"OutlineButton", levels_pressed]])
	_next = row.get_child(0)


func show_result(model_name: String, level_name: String, has_next: bool) -> void:
	_text.text = "%s ha superado %s." % [model_name, level_name]
	_next.visible = has_next
