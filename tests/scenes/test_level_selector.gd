extends GutTest

var env := UiTestEnv.new()


func before_each() -> void:
	env.enter()
	watch_signals(SceneRouter)


func after_each() -> void:
	env.exit()


func _open(world_id: StringName) -> Control:
	var s: Control = load("res://scenes/ui/level_selector.tscn").instantiate()
	s.setup({"world_id": world_id})
	return add_child_autofree(s)


func _row(s: Control, n: int) -> Button:
	return s.get_node("%LevelRows").get_child(n - 1)


func test_header_texts() -> void:
	GameState.complete_level(&"tierras_toxicas", 1)
	var t := UiTestEnv.texts(_open(&"tierras_toxicas"))
	assert_has(t, "TIERRAS TÓXICAS")
	assert_has(t, "Superados: 1/4 • Selecciona nivel")
	assert_has(t, "Atrás")
	assert_has(t, "Comenzar")


func test_states_and_texts() -> void:
	GameState.complete_level(&"tierras_toxicas", 1)
	var s := _open(&"tierras_toxicas")
	var r1 := UiTestEnv.texts(_row(s, 1))
	var r2 := UiTestEnv.texts(_row(s, 2))
	var r3 := UiTestEnv.texts(_row(s, 3))
	assert_has(r1, "SUPERADO")
	assert_has(r1, "Nivel 1 • Tutorial")
	assert_has(r2, "DISPONIBLE")
	assert_has(r2, "Travesía clásica entre fosos, troncos y piedras ácidas")
	assert_has(r3, "BLOQUEADO")
	assert_has(r3, "X")
	assert_has(r3, "Supera el Nivel 2 para desbloquear")


func test_preselects_next_available() -> void:
	GameState.complete_level(&"tierras_toxicas", 1)
	var s := _open(&"tierras_toxicas")
	assert_eq(s.selected, 2)
	assert_has(UiTestEnv.texts(s), "Nivel seleccionado: Nivel 2 • Estándar")


func test_preselects_last_when_complete() -> void:
	GameState.complete_level(&"tierras_toxicas", 4)
	assert_eq(_open(&"tierras_toxicas").selected, 4)


func test_tap_selects_unlocked_only() -> void:
	GameState.complete_level(&"cuevas", 1)
	var s := _open(&"cuevas")
	_row(s, 1).pressed.emit()
	assert_eq(s.selected, 1)
	_row(s, 3).pressed.emit()
	assert_eq(s.selected, 1)
	assert_true(_row(s, 3).disabled)


func test_start_navigates_to_game() -> void:
	GameState.complete_level(&"tierras_toxicas", 1)
	var s := _open(&"tierras_toxicas")
	UiTestEnv.button(s, "Comenzar").pressed.emit()
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"game", {"world_id": &"tierras_toxicas", "number": 2}])


func test_refreshes_when_progress_changes() -> void:
	var s := _open(&"cuevas")
	GameState.complete_level(&"cuevas", 1)
	assert_has(UiTestEnv.texts(_row(s, 2)), "DISPONIBLE")
