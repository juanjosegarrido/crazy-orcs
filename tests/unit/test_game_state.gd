extends GutTest

const PATH := "user://tests/state.json"
var original_path: String


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute("user://tests")
	original_path = SaveManager.save_path
	SaveManager.save_path = PATH
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(PATH)
	GameState.reload()
	watch_signals(GameState)


func after_each() -> void:
	SaveManager.save_path = original_path
	GameState.reload()


func test_loads_catalog() -> void:
	assert_eq(GameState.catalog.worlds.size(), 2)
	assert_eq(GameState.progress.active_model().id, &"grimjaw")


func test_select_model_saves_and_emits() -> void:
	GameState.select_model(&"vorgath")
	assert_signal_emitted(GameState, "progress_changed")
	assert_eq(SaveManager.load_data()["active_model"], "vorgath")


func test_set_active_skin_saves() -> void:
	GameState.set_active_skin(&"carmesi")
	assert_eq(SaveManager.load_data()["skins"]["grimjaw"], "carmesi")


func test_complete_level_persists_across_reload() -> void:
	GameState.complete_level(&"cuevas", 1)
	GameState.reload()
	assert_eq(GameState.progress.highest_completed(&"cuevas"), 1)


func test_complete_level_twice_emits_once() -> void:
	GameState.complete_level(&"cuevas", 1)
	GameState.complete_level(&"cuevas", 1)
	assert_signal_emit_count(GameState, "progress_changed", 1)


func test_does_not_load_catalog_at_startup() -> void:  # revisión M1: lo carga el splash, en hilo
	var gs: Node = add_child_autofree(preload("res://scripts/autoload/game_state.gd").new())
	assert_null(gs._catalog)
	assert_eq(gs.catalog.worlds.size(), 2)  # si alguien lo pide antes, se carga igualmente


func test_use_catalog_from_splash() -> void:
	var gs: Node = add_child_autofree(preload("res://scripts/autoload/game_state.gd").new())
	var cat: GameCatalog = load(GameCatalog.CATALOG_PATH)
	gs.use_catalog(cat)
	assert_eq(gs.catalog, cat)
	assert_not_null(gs.progress)
