extends GutTest
## Resto de allSevenLevels_haveExpectedStructure… y allSevenLevels_areFullyPlayable… (GameEngineTest.kt).

var cat: GameCatalog


func before_all() -> void:
	cat = load(GameCatalog.CATALOG_PATH)


func _lvl(w: int, n: int) -> LevelData:
	return cat.worlds[w].level(n)


func _has_visual(l: LevelData, v: ObstacleData.Visual) -> bool:
	return l.obstacles.any(func(o: ObstacleData) -> bool: return o.visual == v)


func _min_ceiling(l: LevelData) -> float:
	return l.ceilings.map(func(c: CeilingData) -> float: return c.ceiling_y).min()


func test_cross_level_structure() -> void:
	var t1 := _lvl(0, 1)
	var t2 := _lvl(0, 2)
	var t3 := _lvl(0, 3)
	var t4 := _lvl(0, 4)
	var c1 := _lvl(1, 1)
	var c2 := _lvl(1, 2)
	var c3 := _lvl(1, 3)
	var slope := func(s: TerrainSegmentData) -> bool: return TerrainProfile.is_slope(s)
	assert_lt(t1.total_length, t2.total_length)
	assert_true(t3.terrain.any(slope))
	assert_true(_has_visual(t2, ObstacleData.Visual.CUT_LOG) and _has_visual(t2, ObstacleData.Visual.MOSSY_STONE))
	var max_t2: float = t2.obstacles.map(func(o: ObstacleData) -> float: return o.height).max()
	assert_gte(t4.obstacles.filter(func(o: ObstacleData) -> bool: return o.height >= max_t2 * 1.5).size(), 3)
	assert_false(c1.ceilings.is_empty())
	assert_lt(_min_ceiling(c2), _min_ceiling(c1))
	assert_true(_has_visual(c1, ObstacleData.Visual.STALAGMITE) and _has_visual(c1, ObstacleData.Visual.CAVE_BOULDER))
	assert_true(c3.terrain.any(slope))
	var big_drop := false
	for i in c3.terrain.size() - 1:
		big_drop = big_drop or c3.terrain[i].end_y - c3.terrain[i + 1].start_y >= 100.0
	assert_true(big_drop)


func test_ceilings_only_in_caves() -> void:  # regla 12 de CONTEXT.md
	for l: LevelData in cat.worlds[0].levels:
		assert_true(l.ceilings.is_empty(), l.display_name)
		for o: ObstacleData in l.obstacles:
			assert_true(o.visual in [ObstacleData.Visual.CUT_LOG, ObstacleData.Visual.MOSSY_STONE], l.display_name)
	for l: LevelData in cat.worlds[1].levels:
		for o: ObstacleData in l.obstacles:
			assert_true(o.visual in [ObstacleData.Visual.CAVE_BOULDER, ObstacleData.Visual.STALAGMITE], l.display_name)


func test_every_level_completable() -> void:
	for w: WorldData in cat.worlds:
		for l: LevelData in w.levels:
			var sim := RunSimulation.new(l, cat.config)
			sim.start()
			Autopilot.play(sim)
			assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5], l.display_name)


func test_levels_well_formed() -> void:
	for w: WorldData in cat.worlds:
		for l: LevelData in w.levels:
			for i in l.terrain.size() - 1:
				assert_eq(l.terrain[i].end_x, l.terrain[i + 1].start_x, l.display_name)
			assert_gte(l.terrain[-1].end_x, l.total_length + 400.0, l.display_name)
			assert_lt(l.finish.x, l.total_length, l.display_name)
			var ids := {}
			for o: ObstacleData in l.obstacles:
				ids[o.id] = true
			assert_eq(ids.size(), l.obstacles.size(), l.display_name)
