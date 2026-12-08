class_name SafeMarginContainer
extends MarginContainer
## Margen de pantalla del theme (variación ScreenMargin) más el área segura del dispositivo.
## Los márgenes se calculan en ejecución: es maquetación según el dispositivo, no estilo.
## Se recalcula al entrar en el árbol, al cambiar el tamaño y cada CHECK_INTERVAL segundos,
## porque girar el móvil 180° mueve la muesca de lado sin cambiar el tamaño.

const CHECK_INTERVAL := 0.5
const _NAMES := ["margin_left", "margin_top", "margin_right", "margin_bottom"]

## Devuelve {"screen": Vector2i, "safe": Rect2i}. Inyectable para los tests.
var safe_area_provider: Callable = func() -> Dictionary:
	return {"screen": DisplayServer.screen_get_size(), "safe": DisplayServer.get_display_safe_area()}

var _last := Vector4(-1, -1, -1, -1)
var _since_check := 0.0


func _enter_tree() -> void:
	var vp := get_viewport()
	if not vp.size_changed.is_connected(_apply):
		vp.size_changed.connect(_apply)
	_last = Vector4(-1, -1, -1, -1)
	_apply()


func _exit_tree() -> void:
	var vp := get_viewport()
	if vp != null and vp.size_changed.is_connected(_apply):
		vp.size_changed.disconnect(_apply)


func _process(delta: float) -> void:
	_since_check += delta
	if _since_check >= CHECK_INTERVAL:
		_since_check = 0.0
		_apply()


func _apply() -> void:
	if not is_inside_tree():
		return
	var info: Dictionary = safe_area_provider.call()
	var safe := SafeArea.margins(info.screen, info.safe, get_viewport().get_visible_rect().size)
	if safe == _last:
		return
	_last = safe
	for i in 4:
		remove_theme_constant_override(_NAMES[i])
		add_theme_constant_override(_NAMES[i], get_theme_constant(_NAMES[i]) + int(safe[i]))
