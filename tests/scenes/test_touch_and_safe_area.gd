extends GutTest

var env := UiTestEnv.new()


func before_each() -> void:
	env.enter()


func after_each() -> void:
	env.exit()


func test_margins_from_cutout() -> void:
	var m := SafeArea.margins(Vector2i(2400, 1080), Rect2i(100, 0, 2300, 1080), Vector2(1600, 720))
	assert_almost_eq(m, Vector4(66.67, 0, 0, 0), Vector4(0.01, 0.01, 0.01, 0.01))


func test_margins_without_cutout_are_zero() -> void:
	assert_eq(SafeArea.margins(Vector2i(2400, 1080), Rect2i(0, 0, 2400, 1080), Vector2(1600, 720)), Vector4.ZERO)


func test_margins_right_and_bottom() -> void:
	var m := SafeArea.margins(Vector2i(2400, 1080), Rect2i(0, 0, 2280, 1020), Vector2(1600, 720))
	assert_almost_eq(m, Vector4(0, 0, 80, 40), Vector4(0.01, 0.01, 0.01, 0.01))


func test_buttons_at_least_84_units() -> void:
	for path: String in ["main_menu", "avatar_selection", "level_selector", "hud",
			"overlays/ready_panel", "overlays/pause_panel", "overlays/finished_panel", "overlays/game_over_panel"]:
		var s: Node = add_child_autofree(load("res://scenes/ui/%s.tscn" % path).instantiate())
		await wait_process_frames(1)
		for b: Button in s.find_children("*", "Button", true, false):
			assert_gte(maxf(b.custom_minimum_size.y, b.size.y), 84.0, "%s · %s" % [path, b.text])


func test_screens_have_safe_margin() -> void:
	for path: String in ["main_menu", "avatar_selection", "level_selector", "hud"]:
		var s: Node = add_child_autofree(load("res://scenes/ui/%s.tscn" % path).instantiate())
		var margin: Node = s.find_child("SafeMargin", true, false)
		assert_true(margin is SafeMarginContainer, path)


func _margin_with(safe: Rect2i) -> SafeMarginContainer:
	var m := SafeMarginContainer.new()
	m.theme_type_variation = &"ScreenMargin"
	m.safe_area_provider = func() -> Dictionary: return {"screen": Vector2i(2400, 1080), "safe": safe}
	return m


func test_rotation_180_moves_margin_to_other_side() -> void:  # revisión M2
	var m := _margin_with(Rect2i(100, 0, 2300, 1080))  # muesca a la izquierda
	add_child_autofree(m)
	var base := m.get_theme_constant("margin_right")
	var left_before := m.get_theme_constant("margin_left")
	m.safe_area_provider = func() -> Dictionary: return {"screen": Vector2i(2400, 1080), "safe": Rect2i(0, 0, 2300, 1080)}
	m._process(SafeMarginContainer.CHECK_INTERVAL + 0.01)  # el móvil gira: la muesca pasa a la derecha
	assert_gt(left_before, m.get_theme_constant("margin_left"))
	assert_gt(m.get_theme_constant("margin_right"), base)


func test_no_errors_out_of_tree_and_reapplies_on_return() -> void:  # revisión M2
	var m := _margin_with(Rect2i(0, 0, 2400, 1080))
	add_child(m)
	remove_child(m)
	get_tree().root.size_changed.emit()  # pantalla fuera del árbol: no debe fallar
	m.safe_area_provider = func() -> Dictionary: return {"screen": Vector2i(2400, 1080), "safe": Rect2i(200, 0, 2200, 1080)}
	add_child(m)
	assert_gt(m.get_theme_constant("margin_left"), 100)
	m.queue_free()
