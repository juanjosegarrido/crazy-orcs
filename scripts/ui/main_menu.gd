extends Control
## Menú principal (MainMenuScreen.kt): Guerrero activo, Seleccionar Avatar y una tarjeta por Mundo.

@onready var _preview: OrcPreview = %OrcPreview
@onready var _name: Label = %WarriorName
@onready var _role: Label = %WarriorRole
@onready var _skin: Label = %WarriorSkin
@onready var _cards: VBoxContainer = %WorldCards


func _ready() -> void:
	%AvatarButton.pressed.connect(SceneRouter.go_to.bind(&"avatar_selection", {}))
	for w: WorldData in GameState.catalog.worlds:
		_cards.add_child(_make_card(w))
	GameState.progress_changed.connect(_refresh)
	_refresh()


func _make_card(w: WorldData) -> Button:
	var card := Button.new()
	card.theme_type_variation = &"WorldCard"
	card.custom_minimum_size = Vector2(0, 160)
	card.set_meta("world_id", w.id)
	card.pressed.connect(SceneRouter.go_to.bind(&"level_selector", {"world_id": w.id}))
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 24
	row.offset_right = -24
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.theme_type_variation = &"TightColumn"
	for spec: Array in [[w.display_name, &"CardTitle"], [w.subtitle, &"MutedLabel"], ["", &"ProgressLabel"]]:
		var l := Label.new()
		l.text = spec[0]
		l.theme_type_variation = spec[1]
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(l)
		if spec[1] == &"ProgressLabel":
			card.set_meta("progress_label", l)
	var go := Label.new()
	go.text = "Niveles >"
	go.theme_type_variation = &"BadgeLabel"
	go.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	go.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	row.add_child(go)
	card.add_child(row)
	return card


func _refresh() -> void:
	var p := GameState.progress
	var model := p.active_model()
	var skin := p.skin_for(model.id)
	_preview.show_avatar(model, skin)
	_name.text = model.display_name
	_role.text = model.role_title
	_skin.text = "Piel: %s" % skin.display_name
	for card: Node in _cards.get_children():
		var w := GameState.catalog.world(card.get_meta("world_id"))
		var progress_label: Label = card.get_meta("progress_label")
		progress_label.text = "Progreso: %d / %d niveles" % [p.highest_completed(w.id), w.levels.size()]
