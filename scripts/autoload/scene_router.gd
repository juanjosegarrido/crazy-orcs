extends Node
## Navegación entre pantallas con pila, como el backStack de Kotlin, y botón Atrás de Android
## (ADR 0006, regla 14). La pantalla actual decide primero con handle_back() -> bool.

signal navigated(route: StringName, params: Dictionary)

var routes: Dictionary = {
	&"main_menu": "res://scenes/ui/main_menu.tscn",
	&"avatar_selection": "res://scenes/ui/avatar_selection.tscn",
	&"level_selector": "res://scenes/ui/level_selector.tscn",
	&"game": "res://scenes/game/game.tscn",
}
var quit_callable: Callable = func() -> void: get_tree().quit()

var _stack: Array[Node] = []
var _quit_requested := false
## Android entrega NOTIFICATION_WM_GO_BACK_REQUEST dos veces por pulsación: se cuenta una por fotograma.
var _last_go_back_frame := -1


func go_to(route: StringName, params := {}) -> void:
	var top := current()
	if top != null:
		top.get_parent().remove_child(top)
	_push(route, params)


func replace(route: StringName, params := {}) -> void:
	if not _stack.is_empty():
		_stack.pop_back().queue_free()
	_push(route, params)


func reset_to(route: StringName, params := {}) -> void:
	clear()
	_push(route, params)


func back() -> void:
	var top := current()
	if top == null:
		return
	if top.has_method("handle_back") and top.handle_back():
		return
	if _stack.size() == 1:
		if not _quit_requested:
			_quit_requested = true
			quit_callable.call()
		return
	_stack.pop_back().queue_free()
	var previous := current()
	get_tree().root.add_child(previous)
	get_tree().current_scene = previous


## Saca la pantalla actual sin preguntarle (botón "Niveles": la Partida no debe interceptarlo).
func pop() -> void:
	if _stack.size() <= 1:
		return
	_stack.pop_back().queue_free()
	var previous := current()
	get_tree().root.add_child(previous)
	get_tree().current_scene = previous


func current() -> Node:
	return null if _stack.is_empty() else _stack[-1]


func depth() -> int:
	return _stack.size()


## Vacía la pila liberando todas las pantallas.
func clear() -> void:
	for s: Node in _stack:
		s.queue_free()
	_stack.clear()
	_quit_requested = false
	_last_go_back_frame = -1


func _push(route: StringName, params: Dictionary) -> void:
	var screen: Node = load(routes[route]).instantiate()
	if screen.has_method("setup"):
		screen.setup(params)
	_stack.append(screen)
	get_tree().root.add_child(screen)
	get_tree().current_scene = screen
	navigated.emit(route, params)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var frame := Engine.get_process_frames()
		if frame == _last_go_back_frame:
			return
		_last_go_back_frame = frame
		back()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
