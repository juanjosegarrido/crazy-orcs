extends GutTest


func test_curve_endpoints() -> void:
	assert_almost_eq(TapFeedback.curve(0.0), Vector2(0.82, 0.85), Vector2(0.001, 0.001))
	assert_almost_eq(TapFeedback.curve(220.0).x, 1.25, 0.001)
	assert_almost_eq(TapFeedback.curve(680.0).y, 0.0, 0.001)
	assert_almost_eq(TapFeedback.curve(5000.0), Vector2(1.25, 0.0), Vector2(0.001, 0.001))


func test_curve_is_ease_out() -> void:
	assert_gt(TapFeedback.curve(110.0).x, (0.82 + 1.25) / 2.0)  # más rápido al principio


func test_show_at_moves_and_restarts() -> void:
	var tf: TapFeedback = add_child_autofree(TapFeedback.new())
	tf.show_at(Vector2(900, 300))
	assert_eq(tf.position, Vector2(900, 300))
	assert_true(tf.visible)


func test_touch_zones_report_tap_position() -> void:
	var tz: TouchZones = add_child_autofree(TouchZones.new())
	tz.size = Vector2(1280, 720)
	watch_signals(tz)
	var e := InputEventScreenTouch.new()
	e.pressed = true
	e.position = Vector2(900, 300)
	tz.process_touch(e)
	assert_signal_emitted_with_parameters(tz, "jump_tapped", [Vector2(900, 300)])
