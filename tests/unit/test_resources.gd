extends GutTest


func test_game_config_defaults_match_kotlin() -> void:
	var c := GameConfig.new()
	assert_eq([c.orc_width, c.orc_height, c.run_speed, c.gravity], [44.0, 52.0, 390.0, -3400.0])
	assert_eq([c.jump_velocity, c.double_jump_velocity, c.max_jumps, c.max_lives], [960.0, 880.0, 2, 5])
	assert_eq([c.death_duration, c.countdown_duration, c.finish_width, c.finish_height, c.max_step_delta],
		[0.72, 1.5, 36.0, 150.0, 0.05])


func test_pit_and_ceiling_defaults() -> void:
	var p := PitData.new()
	assert_eq([p.base_y, p.depth, p.spike_height, p.is_long], [0.0, 54.0, 26.0, false])
	assert_eq(CeilingData.new().stalactite_height, 30.0)


func test_level_data_starts_empty() -> void:
	var l := LevelData.new()
	assert_eq([l.terrain.size(), l.obstacles.size(), l.pits.size(), l.ceilings.size(), l.tutorial.size()],
		[0, 0, 0, 0, 0])


func test_lookups() -> void:
	var lvl := LevelData.new()
	lvl.number = 2
	var w := WorldData.new()
	w.id = &"cuevas"
	w.levels = [lvl]
	var cat := GameCatalog.new()
	cat.worlds = [w]
	assert_eq(cat.world(&"cuevas"), w)
	assert_eq(w.level(2), lvl)
	assert_null(cat.world(&"nada"))
	assert_null(w.level(9))


func test_catalog_path_constant() -> void:
	assert_eq(GameCatalog.CATALOG_PATH, "res://data/catalogo.tres")
