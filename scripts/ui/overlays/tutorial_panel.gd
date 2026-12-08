extends Overlay
## Aviso de tutorial: título, mensaje y "toca para continuar". No recibe toques: el toque lo
## recoge TouchZones y GameSession cierra el Aviso sin saltar. Así hay un solo camino en todas
## las plataformas (en Android el clic emulado y el toque llegan en orden distinto que en escritorio).

var _title: Label
var _message: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel()
	_title = _label("", &"TitleLabel")
	_message = _label("")
	_label("Toca cualquier lugar de la pantalla para continuar", &"AccentLabel")
	for c: Control in find_children("*", "Control", true, false):
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_trigger(t: TutorialTriggerData) -> void:
	_title.text = t.title
	_message.text = t.message
