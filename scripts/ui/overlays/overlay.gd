class_name Overlay
extends Control
## Base de los paneles de la Partida: fondo atenuado opcional y panel central del theme.
## Solo emiten señales; GameSession decide qué hacer.

const MIN_TOUCH := 84.0  # 48 dp

var _box: VBoxContainer


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


## Construye el panel y devuelve la columna donde van los textos y botones.
func _panel(dim := true) -> VBoxContainer:
	if dim:
		var dimmer := Panel.new()
		dimmer.theme_type_variation = &"Dimmer"
		dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dimmer)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	panel.theme_type_variation = &"OverlayPanel"
	panel.custom_minimum_size = Vector2(520, 0)
	center.add_child(panel)
	_box = VBoxContainer.new()
	_box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(_box)
	return _box


func _label(text: String, variation: StringName = &"") -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(480, 0)
	_box.add_child(l)
	return l


func _buttons(specs: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for spec: Array in specs:  # [texto, variación, señal]
		var b := Button.new()
		b.text = spec[0]
		b.theme_type_variation = spec[1]
		b.custom_minimum_size = Vector2(200, MIN_TOUCH)
		b.focus_mode = Control.FOCUS_NONE  # en la Partida la barra espaciadora es para saltar
		b.pressed.connect((spec[2] as Signal).emit)
		row.add_child(b)
	_box.add_child(row)
	return row
