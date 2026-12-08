extends GutTest

var cat: GameCatalog


func before_all() -> void:
	cat = load(GameCatalog.CATALOG_PATH)


func test_round_trip() -> void:
	var p := PlayerProgress.new(cat)
	p.select_model(&"kragor")
	p.set_active_skin(&"carmesi")
	p.mark_completed(&"cuevas", 2)
	var q := SaveCodec.decode(SaveCodec.encode(p), cat)
	assert_eq([q.active_model().id, q.skin_for(&"kragor").id, q.highest_completed(&"cuevas")], [&"kragor", &"carmesi", 2])


func test_round_trip_through_json_text() -> void:
	var p := PlayerProgress.new(cat)
	p.mark_completed(&"tierras_toxicas", 3)
	var text := JSON.stringify(SaveCodec.encode(p))
	assert_eq(SaveCodec.decode(JSON.parse_string(text), cat).highest_completed(&"tierras_toxicas"), 3)


func test_encode_has_version_1() -> void:
	assert_eq(SaveCodec.encode(PlayerProgress.new(cat))["save_version"], 1)


func test_decode_fixture_v1() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/saves/v1.json"))
	var p := SaveCodec.decode(data, cat)
	assert_eq([p.active_model().id, p.skin_for(&"kragor").id, p.highest_completed(&"tierras_toxicas")],
		[&"kragor", &"carmesi", 2])


func test_decode_tolerates_invalid_values() -> void:
	var p := SaveCodec.decode({"save_version": 1, "active_model": "nadie", "skins": {"grimjaw": "morado"},
		"highest_completed": {"tierras_toxicas": 99, "cuevas": -3}}, cat)
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"verde_clasico"])
	assert_eq([p.highest_completed(&"tierras_toxicas"), p.highest_completed(&"cuevas")], [4, 0])


func test_decode_empty_garbage_or_newer_gives_empty_progress() -> void:
	for data: Variant in [{}, "basura", null, {"save_version": 2, "active_model": "kragor"}]:
		var p := SaveCodec.decode(data, cat)
		assert_eq([p.active_model().id, p.highest_completed(&"tierras_toxicas")], [&"grimjaw", 0])


func test_skin_of_unknown_model_is_ignored() -> void:  # revisión final M3
	var p := SaveCodec.decode({"save_version": 1, "active_model": "grimjaw",
		"skins": {"grimjaw": "verde_clasico", "xxx": "carmesi"}, "highest_completed": {}}, cat)
	assert_eq(p.skin_for(&"grimjaw").id, &"verde_clasico")
