extends GutTest

const STUB := "res://tests/helpers/stub_screen.tscn"
var saved_routes: Dictionary


func before_each() -> void:
	saved_routes = SceneRouter.routes
	SceneRouter.routes = {&"main_menu": STUB}
	SceneRouter.clear()
	watch_signals(SceneRouter)


func after_each() -> void:
	SceneRouter.clear()
	SceneRouter.routes = saved_routes


func _splash(min_seconds: float) -> Control:
	var s: Control = load("res://scenes/ui/splash.tscn").instantiate()
	s.min_seconds = min_seconds
	add_child(s)
	return s


func test_goes_to_main_menu_after_load_and_min_time() -> void:
	var s := _splash(0.1)
	await wait_seconds(0.4)
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"main_menu", {}])
	assert_false(is_instance_valid(s) and s.is_inside_tree())  # el splash se libera solo


func test_not_before_min_time() -> void:
	var s := _splash(5.0)
	await wait_seconds(0.2)
	assert_signal_not_emitted(SceneRouter, "navigated")
	s.queue_free()


func test_progress_bar_reaches_100_when_loaded() -> void:
	var s := _splash(5.0)
	await wait_seconds(0.2)
	assert_eq(s.get_node("%LoadingBar").value, 100.0)
	s.queue_free()


func test_hands_loaded_catalog_to_game_state() -> void:  # revisión M1
	_splash(0.05)
	await wait_seconds(0.3)
	assert_eq(GameState.catalog, load(GameCatalog.CATALOG_PATH))
	assert_not_null(GameState.progress)
