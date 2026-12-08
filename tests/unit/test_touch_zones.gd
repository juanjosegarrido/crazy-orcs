extends GutTest

var tz: TouchZones


func _touch(x: float, index := 0, pressed := true) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.pressed = pressed
	e.position = Vector2(x, 300)
	e.index = index
	return e


func before_each() -> void:
	tz = add_child_autofree(TouchZones.new())
	tz.size = Vector2(1280, 720)
	watch_signals(tz)


func test_actions_exist() -> void:
	assert_true(InputMap.has_action("jump"))
	assert_true(InputMap.has_action("ability"))
	var keys := InputMap.action_get_events("jump").filter(func(e: InputEvent) -> bool:
		return e is InputEventKey and (e as InputEventKey).physical_keycode == KEY_SPACE)
	assert_eq(keys.size(), 1)
	assert_eq(InputMap.action_get_events("ability").size(), 0)


func test_right_half_jumps_left_half_ability() -> void:
	tz.process_touch(_touch(900))
	tz.process_touch(_touch(100))
	assert_signal_emit_count(tz, "jump_pressed", 1)
	assert_signal_emit_count(tz, "ability_pressed", 1)


func test_release_does_nothing() -> void:
	tz.process_touch(_touch(900, 0, false))
	assert_signal_emit_count(tz, "jump_pressed", 0)


func test_two_simultaneous_touches_emit_two_jumps() -> void:
	tz.process_touch(_touch(900, 0))
	tz.process_touch(_touch(1000, 1))
	assert_signal_emit_count(tz, "jump_pressed", 2)


func test_jump_action_emits() -> void:
	var e := InputEventAction.new()
	e.action = "jump"
	e.pressed = true
	tz._unhandled_input(e)
	assert_signal_emit_count(tz, "jump_pressed", 1)
