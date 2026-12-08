extends GutTest

var env := UiTestEnv.new()
var menu: Control


func before_each() -> void:
	env.enter()
	watch_signals(SceneRouter)
	menu = add_child_autofree(load("res://scenes/ui/main_menu.tscn").instantiate())


func after_each() -> void:
	env.exit()


func test_static_texts() -> void:
	var t := UiTestEnv.texts(menu)
	for s: String in ["CRAZY ORCS", "GUERRERO ACTIVO", "Seleccionar Avatar", "SELECCIONAR MUNDO",
			"Elige un mundo para ver y desbloquear sus niveles"]:
		assert_has(t, s)


func test_shows_active_warrior() -> void:
	var t := UiTestEnv.texts(menu)
	assert_has(t, "Grimjaw")
	assert_has(t, "Señor de Guerra")
	assert_has(t, "Piel: Verde Clásico")


func test_world_cards() -> void:
	var t := UiTestEnv.texts(menu)
	assert_has(t, "Tierras Tóxicas")
	assert_has(t, "3 niveles • Estalagmitas, terreno multinivel y techos letales")
	assert_has(t, "Progreso: 0 / 4 niveles")
	assert_has(t, "Niveles >")


func test_world_progress_refreshes() -> void:
	GameState.complete_level(&"cuevas", 1)
	assert_has(UiTestEnv.texts(menu), "Progreso: 1 / 3 niveles")


func test_warrior_refreshes() -> void:
	GameState.select_model(&"kragor")
	assert_has(UiTestEnv.texts(menu), "Kragor")


func test_world_card_navigates() -> void:
	menu.get_node("%WorldCards").get_child(1).pressed.emit()
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"level_selector", {"world_id": &"cuevas"}])


func test_avatar_button_navigates() -> void:
	UiTestEnv.button(menu, "Seleccionar Avatar").pressed.emit()
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"avatar_selection", {}])
