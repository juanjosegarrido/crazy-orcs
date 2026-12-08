extends Overlay
## Aviso de tutorial: título, mensaje y "toca para continuar". Cualquier toque lo cierra.

signal dismissed

var _title: Label
var _message: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_panel()
	_title = _label("", &"TitleLabel")
	_message = _label("")
	_label("Toca cualquier lugar de la pantalla para continuar", &"AccentLabel")


func show_trigger(t: TutorialTriggerData) -> void:
	_title.text = t.title
	_message.text = t.message


func _gui_input(event: InputEvent) -> void:
	var tap: bool = (event is InputEventScreenTouch and event.pressed) \
		or (event is InputEventMouseButton and event.pressed)
	if tap:
		accept_event()
		dismissed.emit()
