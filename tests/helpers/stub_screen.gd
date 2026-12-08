extends Control
## Ayudante de test: pantalla falsa que registra setup/_ready y decide si resuelve Atrás.

var events: Array[String] = []
var params: Dictionary = {}
var back_result := false


func setup(p: Dictionary) -> void:
	params = p
	events.append("setup")


func _ready() -> void:
	events.append("ready")


func handle_back() -> bool:
	return back_result
