class_name TouchZones
extends Control
## Zonas táctiles de la Partida: mitad derecha = Salto, mitad izquierda = Habilidad extra
## (reservada). Un salto por cada dedo que baja, como en Kotlin. En escritorio, la acción `jump`.

signal jump_pressed
signal ability_pressed
## Posición en pantalla de cada toque de salto (para el indicador de toque).
signal jump_tapped(position: Vector2)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		process_touch(event)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("jump", false, true):
		jump_pressed.emit()
	elif event.is_action_pressed("ability", false, true):
		ability_pressed.emit()


func process_touch(ev: InputEventScreenTouch) -> void:
	if not ev.pressed:
		return
	if ev.position.x >= size.x * 0.5:
		jump_tapped.emit(ev.position)
		jump_pressed.emit()
	else:
		ability_pressed.emit()
