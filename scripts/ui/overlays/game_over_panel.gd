extends Overlay
## Game Over (mejora de la paridad): Reintentar y Niveles.

signal retry_pressed
signal levels_pressed


func _ready() -> void:
	_panel()
	_label("GAME OVER", &"DangerTitleLabel")
	_buttons([["Reintentar", &"ActionButton", retry_pressed], ["Niveles", &"OutlineButton", levels_pressed]])
