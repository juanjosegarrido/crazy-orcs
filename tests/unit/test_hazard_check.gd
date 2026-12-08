extends GutTest

const K := HazardCheck.Kind


func _orc(x: float, y: float) -> OrcState:
	var o := OrcState.new()
	o.x = x
	o.y = y
	return o


func test_obstacle_overlap_uses_insets() -> void:
	var l := LevelFactory.level(2000, 2000)
	l.obstacles = [LevelFactory.obstacle(100, 50, 68)]
	assert_eq(HazardCheck.check(_orc(100 - 44 + 9.1, 0), l), K.OBSTACLE)  # 6 + 3 de margen
	assert_eq(HazardCheck.check(_orc(100 - 44 + 8.9, 0), l), K.NONE)


func test_obstacle_top_also_kills() -> void:
	var l := LevelFactory.level(2000, 2000)
	l.obstacles = [LevelFactory.obstacle(100, 50, 68)]
	assert_eq(HazardCheck.check(_orc(110, 55), l), K.OBSTACLE)  # encima: el pie a 61 < 65


func test_over_pit_uses_center_with_4_margin() -> void:
	var pits: Array[PitData] = [LevelFactory.pit(100, 122)]
	assert_eq([HazardCheck.is_over_pit(104.1, pits), HazardCheck.is_over_pit(103.9, pits), HazardCheck.is_over_pit(217.9, pits)],
		[true, false, true])


func test_spikes_kill_at_minus_28() -> void:
	var l := LevelFactory.level(2000, 2000)
	l.pits = [LevelFactory.pit(100, 122)]
	assert_eq([HazardCheck.check(_orc(130, -28.0), l), HazardCheck.check(_orc(130, -27.0), l)], [K.PIT, K.NONE])


func test_ceiling_kills_when_head_reaches_tip() -> void:
	var l := LevelFactory.level(2000, 2000)
	l.ceilings = [LevelFactory.ceiling(0, 500, 230, 32)]
	assert_eq([HazardCheck.check(_orc(100, 146.0), l), HazardCheck.check(_orc(100, 145.0), l)], [K.CEILING, K.NONE])


func test_orc_state_defaults() -> void:
	var o := OrcState.new()
	assert_eq([o.width, o.height, o.grounded, o.jumps_used, o.jumped_from_ground], [44.0, 52.0, true, 0, false])
