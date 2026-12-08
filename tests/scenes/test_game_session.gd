extends GutTest

const P := RunSimulation.Phase
var session: Node
var original_path: String


func before_each() -> void:
	original_path = SaveManager.save_path
	SaveManager.save_path = "user://tests/session.json"
	DirAccess.make_dir_recursive_absolute("user://tests")
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(SaveManager.save_path)
	GameState.reload()
	session = add_child_autofree(load("res://scenes/game/game.tscn").instantiate())


func after_each() -> void:
	SaveManager.save_path = original_path
	GameState.reload()


func _start() -> void:
	session.get_node("%ReadyPanel").start_pressed.emit()


func test_defaults_to_toxic_1() -> void:
	assert_eq(session.sim.level.display_name, "Tierras Tóxicas • Nivel 1")


func test_setup_selects_level() -> void:
	var other: Node = load("res://scenes/game/game.tscn").instantiate()
	other.setup({"world_id": &"cuevas", "number": 2})
	add_child_autofree(other)
	assert_eq(other.sim.level.display_name, "Cuevas • Nivel 2")


func test_tap_in_ready_does_not_start() -> void:  # en Kotlin solo arranca el botón Start
	session.on_tap(&"jump")
	assert_eq(session.sim.phase, P.READY)


func test_start_then_tap_jumps() -> void:
	_start()
	assert_eq(session.sim.phase, P.PLAYING)
	session.on_tap(&"jump")
	assert_eq(session.sim.orc.vy, 960.0)


func test_ability_tap_does_not_jump() -> void:
	_start()
	session.on_tap(&"ability")
	assert_eq(session.sim.orc.vy, 0.0)


func test_tap_that_dismisses_tutorial_does_not_jump() -> void:
	_start()
	while session.sim.phase == P.PLAYING:
		session._physics_process(1.0 / 60.0)
	assert_eq(session.sim.phase, P.TUTORIAL_PAUSED)
	session.on_tap(&"jump")
	assert_eq([session.sim.phase, session.sim.orc.vy, session.sim.orc.grounded], [P.PLAYING, 0.0, true])


func test_finished_marks_level_completed() -> void:
	_start()
	session.sim.orc.x = 6300.0
	session.sim.orc.y = 52.0
	for i in 120:
		if session.sim.phase == P.TUTORIAL_PAUSED:
			session.on_tap(&"jump")  # al teletransportar, saltan los Avisos que quedan atrás
		session._physics_process(1.0 / 60.0)
	assert_eq(session.sim.phase, P.FINISHED)
	assert_eq(GameState.progress.level_state(&"tierras_toxicas", 1), PlayerProgress.LevelState.COMPLETED)


func test_handle_back_pauses_and_resumes() -> void:
	assert_false(session.handle_back())  # READY: el router vuelve al selector
	_start()
	assert_true(session.handle_back())
	assert_eq(session.sim.phase, P.PAUSED)
	assert_true(session.handle_back())
	assert_eq(session.sim.phase, P.PLAYING)


func test_hud_pause_button_pauses() -> void:
	_start()
	session.get_node("%HUD").pause_pressed.emit()
	assert_eq(session.sim.phase, P.PAUSED)


func test_app_paused_pauses_run() -> void:
	_start()
	session._notification(NOTIFICATION_APPLICATION_PAUSED)
	assert_eq(session.sim.phase, P.PAUSED)


func test_game_buttons_never_take_focus() -> void:  # revisión M5: la barra espaciadora salta, no pulsa botones
	for b: Button in session.find_children("*", "Button", true, false):
		assert_eq(b.focus_mode, Control.FOCUS_NONE, b.text)
