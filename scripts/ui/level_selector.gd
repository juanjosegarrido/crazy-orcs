extends Control
## Selector de niveles de un Mundo (LevelSelectorScreen.kt), con la Preselección nueva (CONTEXT.md, regla 9).

const S := PlayerProgress.LevelState

var world_id: StringName = &"tierras_toxicas"
var selected: int = 1

@onready var _rows: VBoxContainer = %LevelRows


func setup(params: Dictionary) -> void:
	world_id = params.get("world_id", world_id)


func _ready() -> void:
	%BackButton.pressed.connect(SceneRouter.back)
	%StartButton.pressed.connect(_start)
	var world := GameState.catalog.world(world_id)
	%WorldTitle.text = world.display_name.to_upper()
	for l: LevelData in world.levels:
		_rows.add_child(_make_row(l))
	GameState.progress_changed.connect(_on_progress_changed)
	_on_progress_changed()


func _make_row(l: LevelData) -> Button:
	var row := Button.new()
	row.theme_type_variation = &"LevelRow"
	row.custom_minimum_size = Vector2(0, 96)
	row.toggle_mode = true
	row.set_meta("number", l.number)
	row.pressed.connect(_select.bind(l.number))
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 20
	h.offset_right = -20
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var labels: Array[Label] = []  # número, título, subtítulo y estado, en ese orden
	for spec: Array in [[&"BadgeLabel", false], [&"", true], [&"StatusLabel", false]]:
		var node: Control
		if spec[1]:
			node = VBoxContainer.new()
			node.alignment = BoxContainer.ALIGNMENT_CENTER
			node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			for variation: StringName in [&"CardTitle", &"MutedLabel"]:
				var l2 := Label.new()
				l2.theme_type_variation = variation
				l2.mouse_filter = Control.MOUSE_FILTER_IGNORE
				node.add_child(l2)
				labels.append(l2)
		else:
			node = Label.new()
			node.theme_type_variation = spec[0]
			node.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			node.custom_minimum_size = Vector2(56, 0)
			(node as Label).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			labels.append(node)
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(node)
	row.add_child(h)
	row.set_meta("labels", labels)
	return row


func _on_progress_changed() -> void:
	selected = GameState.progress.preselected_level(world_id)
	_refresh()


func _select(number: int) -> void:
	if GameState.progress.level_state(world_id, number) != S.LOCKED:
		selected = number
	_refresh()


func _refresh() -> void:
	var p := GameState.progress
	var world := GameState.catalog.world(world_id)
	%Progress.text = "Superados: %d/%d • Selecciona nivel" % [p.highest_completed(world_id), world.levels.size()]
	var model := p.active_model()
	%OrcPreview.show_avatar(model, p.skin_for(model.id))
	%WarriorName.text = model.display_name
	for row: Button in _rows.get_children():
		var n: int = row.get_meta("number")
		var l := world.level(n)
		var state := p.level_state(world_id, n)
		var labels: Array[Label] = row.get_meta("labels")
		labels[0].text = "X" if state == S.LOCKED else str(n)
		labels[1].text = l.short_label
		labels[2].text = "Supera el Nivel %d para desbloquear" % (n - 1) if state == S.LOCKED else l.subtitle
		labels[3].text = ["BLOQUEADO", "DISPONIBLE", "SUPERADO"][state]
		row.disabled = state == S.LOCKED
		row.set_pressed_no_signal(n == selected)
	%SelectedLabel.text = "Nivel seleccionado: %s" % world.level(selected).short_label
	%StartButton.disabled = p.level_state(world_id, selected) == S.LOCKED


func _start() -> void:
	SceneRouter.go_to(&"game", {"world_id": world_id, "number": selected})
