extends GutTest

var hud: Control
var cat: GameCatalog


func before_each() -> void:
	cat = load(GameCatalog.CATALOG_PATH)
	hud = add_child_autofree(load("res://scenes/ui/hud.tscn").instantiate())
	var m := cat.model(&"grimjaw")
	hud.show_run(cat.world(&"tierras_toxicas").level(1), m, m.default_skin)
	watch_signals(hud)


func test_lives_heads() -> void:
	hud.update_run(3, 0.0)
	assert_eq(hud.get_node("%Lives").lives, 3)


func test_label_and_percent() -> void:
	hud.update_run(5, 0.5)
	assert_eq(hud.get_node("%LevelLabel").text, "Tierras Tóxicas • Nivel 1 • META: 50%")
	assert_eq(hud.get_node("%AdvanceBar").value, 50.0)


func test_shows_100_at_finish() -> void:
	hud.update_run(5, 1.0)
	assert_eq(hud.get_node("%LevelLabel").text, "Tierras Tóxicas • Nivel 1 • META: 100%")


func test_pause_button_emits() -> void:
	hud.get_node("%PauseButton").pressed.emit()
	assert_signal_emitted(hud, "pause_pressed")


func test_pause_button_touch_size() -> void:
	assert_gte(hud.get_node("%PauseButton").custom_minimum_size.y, 84.0)
