extends GutTest

const P := RunSimulation.Phase
var env := UiTestEnv.new()


func before_each() -> void:
	env.enter()
	SceneRouter.routes[&"game"] = "res://scenes/game/game.tscn"
	SceneRouter.go_to(&"level_selector", {"world_id": &"tierras_toxicas"})
	SceneRouter.go_to(&"game", {"world_id": &"tierras_toxicas", "number": 1})
	watch_signals(SceneRouter)


func after_each() -> void:
	env.exit()


func _game() -> Node:
	return SceneRouter.current()


func _start() -> void:
	_game().get_node("%ReadyPanel").start_pressed.emit()


func test_ready_shows_panel_and_start_button_starts() -> void:
	await wait_process_frames(1)
	assert_true(_game().get_node("%ReadyPanel").visible)
	_start()
	assert_eq(_game().sim.phase, P.PLAYING)


func test_back_by_phase() -> void:
	SceneRouter.back()  # READY: vuelve al selector
	assert_eq(SceneRouter.depth(), 1)
	SceneRouter.go_to(&"game", {"world_id": &"tierras_toxicas", "number": 1})
	_start()
	SceneRouter.back()  # en juego: Pausa
	assert_eq([_game().sim.phase, SceneRouter.depth()], [P.PAUSED, 2])
	SceneRouter.back()  # en Pausa: continúa
	assert_eq(_game().sim.phase, P.PLAYING)
	for phase: P in [P.COUNTDOWN, P.TUTORIAL_PAUSED]:
		_game().sim.phase = phase
		SceneRouter.back()
		assert_eq(_game().sim.phase, P.PAUSED)
		_game().sim.resume()
	for phase: P in [P.FINISHED, P.GAME_OVER]:
		SceneRouter.go_to(&"game", {"world_id": &"tierras_toxicas", "number": 1})
		_game().sim.phase = phase
		var depth := SceneRouter.depth()
		SceneRouter.back()
		assert_eq(SceneRouter.depth(), depth - 1)


func test_retry_replaces_with_full_lives() -> void:
	_start()
	var old := _game()
	old.sim.lives = 2
	old.sim.phase = P.FINISHED
	old.get_node("%FinishedPanel").retry_pressed.emit()
	assert_ne(_game(), old)
	assert_eq([_game().sim.phase, _game().sim.lives, SceneRouter.depth()], [P.READY, 5, 2])


func test_next_level_replaces_game() -> void:
	_game().get_node("%FinishedPanel").next_pressed.emit()
	assert_eq([_game().number, SceneRouter.depth()], [2, 2])
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"game", {"world_id": &"tierras_toxicas", "number": 2}])


func test_levels_goes_back_to_selector() -> void:
	_game().get_node("%PausePanel").levels_pressed.emit()
	assert_eq(SceneRouter.depth(), 1)


func test_menu_resets_to_main_menu() -> void:
	_game().get_node("%PausePanel").menu_pressed.emit()
	assert_eq(SceneRouter.depth(), 1)
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"main_menu", {}])


func test_resume_button_resumes() -> void:
	_start()
	_game().sim.pause()
	_game().get_node("%PausePanel").resume_pressed.emit()
	assert_eq(_game().sim.phase, P.PLAYING)


func test_game_over_shows_panel_not_menu() -> void:
	_game().sim.phase = P.GAME_OVER
	await wait_process_frames(2)
	assert_true(_game().get_node("%GameOverPanel").visible)
	assert_eq(SceneRouter.depth(), 2)


func test_finished_panel_hides_next_on_last_level() -> void:
	SceneRouter.go_to(&"game", {"world_id": &"cuevas", "number": 3})
	_game().sim.phase = P.FINISHED
	await wait_process_frames(2)
	assert_false(UiTestEnv.button(_game().get_node("%FinishedPanel"), "Siguiente Nivel").visible)


func test_levels_from_pause_leaves_game() -> void:  # revisión final C1
	_start()
	_game().sim.pause()
	_game().get_node("%PausePanel").levels_pressed.emit()
	assert_eq(SceneRouter.depth(), 1)


func test_real_touch_dismisses_tutorial_without_jump() -> void:  # revisión final I1: un solo camino para cerrar
	_start()
	while _game().sim.phase == P.PLAYING:
		_game()._physics_process(1.0 / 60.0)
	assert_eq(_game().get_node("%TutorialPanel").mouse_filter, Control.MOUSE_FILTER_IGNORE)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = Vector2(1000, 400)
	_game().get_node("%TouchZones").process_touch(tap)
	assert_eq([_game().sim.phase, _game().sim.orc.vy, _game().sim.orc.grounded], [P.PLAYING, 0.0, true])


func test_back_while_dying_pauses() -> void:  # revisión final I2
	_start()
	_game().sim.phase = P.DYING
	SceneRouter.back()
	assert_eq([_game().sim.phase, SceneRouter.depth()], [P.PAUSED, 2])
	_game().sim.resume()
	assert_eq(_game().sim.phase, P.DYING)
