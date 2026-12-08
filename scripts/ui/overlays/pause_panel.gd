extends Overlay
## Pausa: Continuar, Reintentar, Niveles y Menú.

signal resume_pressed
signal retry_pressed
signal levels_pressed
signal menu_pressed


func _ready() -> void:
	_panel()
	_label("Pausa", &"TitleLabel")
	_buttons([["Continuar", &"ActionButton", resume_pressed], ["Reintentar", &"ChoiceButton", retry_pressed]])
	_buttons([["Niveles", &"OutlineButton", levels_pressed], ["Menú", &"OutlineButton", menu_pressed]])
