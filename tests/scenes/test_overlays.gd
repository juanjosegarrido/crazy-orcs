extends GutTest

const DIR := "res://scenes/ui/overlays/%s.tscn"


func _make(name: String) -> Control:
	var o: Control = add_child_autofree(load(DIR % name).instantiate())
	watch_signals(o)
	return o


func test_ready_panel() -> void:
	var o := _make("ready_panel")
	o.show_for("Grimjaw", "Tierras Tóxicas • Nivel 1")
	var t := UiTestEnv.texts(o)
	assert_has(t, "Grimjaw • Tierras Tóxicas • Nivel 1")
	assert_has(t, "Toca la mitad derecha de la pantalla para saltar / doble salto")
	UiTestEnv.button(o, "Start").pressed.emit()
	assert_signal_emitted(o, "start_pressed")


func test_countdown_3_2_1() -> void:
	var o := _make("countdown")
	var shown: Array = []
	for left: float in [1.5, 0.9, 0.2]:
		o.show_left(left, 1.5)
		shown.append(o.get_node("%Number").text)
	assert_eq(shown, ["3", "2", "1"])


func test_pause_panel_buttons() -> void:
	var o := _make("pause_panel")
	assert_has(UiTestEnv.texts(o), "Pausa")
	for pair: Array in [["Continuar", "resume_pressed"], ["Reintentar", "retry_pressed"], ["Niveles", "levels_pressed"], ["Menú", "menu_pressed"]]:
		UiTestEnv.button(o, pair[0]).pressed.emit()
		assert_signal_emitted(o, pair[1])


func test_tutorial_panel_texts_and_tap() -> void:
	var o := _make("tutorial_panel")
	var t := TutorialTriggerData.new()
	t.title = "SALTO BÁSICO"
	t.message = "Toca la mitad derecha de la pantalla para saltar por encima del tronco."
	o.show_trigger(t)
	var texts := UiTestEnv.texts(o)
	assert_has(texts, "SALTO BÁSICO")
	assert_has(texts, t.message)
	assert_has(texts, "Toca cualquier lugar de la pantalla para continuar")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	tap.position = Vector2(100, 600)  # también en la mitad izquierda
	o._gui_input(tap)
	assert_signal_emitted(o, "dismissed")


func test_finished_panel_text_and_buttons() -> void:
	var o := _make("finished_panel")
	o.show_result("Grimjaw", "Tierras Tóxicas • Nivel 1", true)
	var t := UiTestEnv.texts(o)
	assert_has(t, "¡NIVEL SUPERADO!")
	assert_has(t, "Grimjaw ha superado Tierras Tóxicas • Nivel 1.")
	for pair: Array in [["Siguiente Nivel", "next_pressed"], ["Reintentar", "retry_pressed"], ["Niveles", "levels_pressed"]]:
		UiTestEnv.button(o, pair[0]).pressed.emit()
		assert_signal_emitted(o, pair[1])


func test_finished_hides_next_when_last() -> void:
	var o := _make("finished_panel")
	o.show_result("Grimjaw", "Tierras Tóxicas • Nivel 4", false)
	assert_false(UiTestEnv.button(o, "Siguiente Nivel").visible)


func test_game_over_panel() -> void:
	var o := _make("game_over_panel")
	assert_has(UiTestEnv.texts(o), "GAME OVER")
	UiTestEnv.button(o, "Reintentar").pressed.emit()
	UiTestEnv.button(o, "Niveles").pressed.emit()
	assert_signal_emitted(o, "retry_pressed")
	assert_signal_emitted(o, "levels_pressed")


func test_buttons_touch_size() -> void:
	for name: String in ["ready_panel", "pause_panel", "finished_panel", "game_over_panel"]:
		for b: Button in _make(name).find_children("*", "Button", true, false):
			assert_gte(b.custom_minimum_size.y, 84.0, "%s %s" % [name, b.text])
