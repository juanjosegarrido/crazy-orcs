extends Control
## Selección de Avatar (AvatarSelectionScreen.kt): 1) Modelo, 2) Piel de ese Modelo.
## Elegir Modelo lo hace Guerrero activo; la Piel se elige para el Guerrero activo (regla 10).

@onready var _preview: OrcPreview = %OrcPreview
@onready var _name: Label = %ModelName
@onready var _role: Label = %ModelRole
@onready var _skin_label: Label = %SkinName
@onready var _description: Label = %ModelDescription
@onready var _skin_header: Label = %SkinHeader
@onready var _models: GridContainer = %ModelGrid
@onready var _skins: HBoxContainer = %SkinRow


func _ready() -> void:
	%BackButton.pressed.connect(SceneRouter.back)
	for m: OrcModelData in GameState.catalog.models:
		var b := Button.new()
		b.theme_type_variation = &"ChoiceButton"
		b.custom_minimum_size = Vector2(0, 96)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = "%s\n%s" % [m.display_name, m.role_title]
		b.toggle_mode = true
		b.set_meta("id", m.id)
		b.pressed.connect(func() -> void: GameState.select_model(m.id))
		_models.add_child(b)
	for s: SkinData in GameState.catalog.skins:
		var b := Button.new()
		b.theme_type_variation = &"ChoiceButton"
		b.custom_minimum_size = Vector2(0, 84)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = s.display_name
		b.toggle_mode = true
		b.set_meta("id", s.id)
		b.pressed.connect(func() -> void: GameState.set_active_skin(s.id))
		var swatch := ColorRect.new()  # muestra del color de la Piel: es dato, no estilo
		swatch.color = s.base
		swatch.custom_minimum_size = Vector2(0, 10)
		swatch.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		swatch.offset_top = -10
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(swatch)
		_skins.add_child(b)
	GameState.progress_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var model := GameState.progress.active_model()
	var skin := GameState.progress.skin_for(model.id)
	_preview.show_avatar(model, skin)
	_name.text = model.display_name
	_role.text = model.role_title
	_skin_label.text = "Piel: %s" % skin.display_name
	_description.text = model.description
	_skin_header.text = "2. COLOR DE PIEL DE %s" % model.display_name.to_upper()
	for b: Button in _models.get_children():
		b.set_pressed_no_signal(b.get_meta("id") == model.id)
	for b: Button in _skins.get_children():
		b.set_pressed_no_signal(b.get_meta("id") == skin.id)
