extends GutTest

var env := UiTestEnv.new()
var screen: Control


func before_each() -> void:
	env.enter()
	SceneRouter.go_to(&"main_menu")
	SceneRouter.routes[&"avatar_selection"] = "res://scenes/ui/avatar_selection.tscn"
	SceneRouter.go_to(&"avatar_selection")
	screen = SceneRouter.current()
	watch_signals(GameState)


func after_each() -> void:
	env.exit()


func test_static_texts() -> void:
	var t := UiTestEnv.texts(screen)
	for s: String in ["Atrás", "SELECCIÓN DE AVATAR", "1. MODELO DE ORCO", "2. COLOR DE PIEL DE GRIMJAW"]:
		assert_has(t, s)


func test_preview_info() -> void:
	var t := UiTestEnv.texts(screen)
	assert_has(t, "Piel: Verde Clásico")
	assert_has(t, "Hombrera de acero con pinchos y cicatriz de batalla")


func test_select_model_updates_state_and_header() -> void:
	screen.get_node("%ModelGrid").get_child(1).pressed.emit()  # Kragor
	assert_eq(GameState.progress.active_model().id, &"kragor")
	assert_has(UiTestEnv.texts(screen), "2. COLOR DE PIEL DE KRAGOR")
	assert_has(UiTestEnv.texts(screen), "Piel: Ceniza Oscura")


func test_select_skin_for_active_model() -> void:
	screen.get_node("%SkinRow").get_child(5).pressed.emit()  # Carmesí
	assert_eq(GameState.progress.skin_for(&"grimjaw").id, &"carmesi")
	assert_has(UiTestEnv.texts(screen), "Piel: Carmesí")


func test_back_button_returns_to_menu() -> void:
	UiTestEnv.button(screen, "Atrás").pressed.emit()
	assert_eq(SceneRouter.depth(), 1)


func test_model_and_skin_buttons_are_touch_size() -> void:
	for b: Button in screen.get_node("%ModelGrid").get_children() + screen.get_node("%SkinRow").get_children():
		assert_gte(b.custom_minimum_size.y, 84.0)
