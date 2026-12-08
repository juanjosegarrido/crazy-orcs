class_name SafeMarginContainer
extends MarginContainer
## Margen de pantalla del theme (variación ScreenMargin) más el área segura del dispositivo.
## Los márgenes se calculan en ejecución: es maquetación según el dispositivo, no estilo.


func _ready() -> void:
	get_viewport().size_changed.connect(_apply)
	_apply()


func _apply() -> void:
	var safe := SafeArea.margins(DisplayServer.screen_get_size(), DisplayServer.get_display_safe_area(),
		get_viewport().get_visible_rect().size)
	var names := ["margin_left", "margin_top", "margin_right", "margin_bottom"]
	for i in 4:
		remove_theme_constant_override(names[i])
		var base := get_theme_constant(names[i])
		add_theme_constant_override(names[i], base + int(safe[i]))
