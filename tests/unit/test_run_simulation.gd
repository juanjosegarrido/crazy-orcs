extends GutTest
## Portados de GameEngineTest.kt (mismos niveles, pasos y asserts) más los casos nuevos de la paridad.

const DT := 1.0 / 60.0
const P := RunSimulation.Phase


func _run(sim: RunSimulation, n: int, dt := DT, on_step := Callable()) -> void:
	for i in n:
		if sim.phase != P.PLAYING:
			return
		if on_step.is_valid():
			on_step.call(sim)
		sim.step(dt)


func _slope_level() -> LevelData:
	var l := LevelFactory.level(2500, 2400, 80)
	l.terrain = [LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80), LevelFactory.seg(700, 1100, 80, 30),
		LevelFactory.seg(1100, 1500, 30, 30), LevelFactory.seg(1500, 2200, 80, 80)]
	return l


func test_slopes_auto_and_crash_into_unjumped_step() -> void:  # multilevelTerrain_… (1)
	var sim := RunSimulation.new(_slope_level(), GameConfig.new())
	sim.start()
	var seen := {"max_y": 0.0, "descended": false}
	_run(sim, 300, DT, func(s: RunSimulation) -> void:
		seen.max_y = maxf(seen.max_y, s.orc.y)
		if s.orc.x >= 950 and s.orc.x <= 1250 and s.orc.y < 60:
			seen.descended = true)
	assert_gte(seen.max_y, 75.0)
	assert_true(seen.descended)
	assert_eq([sim.phase, sim.death_cause], [P.DYING, HazardCheck.Kind.STEP_WALL])


func test_jump_before_step_reaches_finish() -> void:  # multilevelTerrain_… (2)
	var sim := RunSimulation.new(_slope_level(), GameConfig.new())
	sim.start()
	var jumped := [false]
	_run(sim, 500, DT, func(s: RunSimulation) -> void:
		if not jumped[0] and s.orc.x + 44 >= 1455:
			s.jump()
			jumped[0] = true)
	assert_eq([sim.phase, sim.lives], [P.FINISHED, 5])


func test_giant_obstacle_single_jump_dies_double_passes() -> void:  # toxicLevel4GiantObstacles_…
	var l := LevelFactory.level(2400, 2200)
	l.obstacles = [LevelFactory.obstacle(520, 62, 156)]
	var single := RunSimulation.new(l, GameConfig.new())
	single.start()
	var done := [false]
	_run(single, 180, DT, func(s: RunSimulation) -> void:
		if not done[0] and s.orc.x >= 420:
			s.jump()
			done[0] = true)
	assert_eq(single.phase, P.DYING)
	var double := RunSimulation.new(l, GameConfig.new())
	double.start()
	var j := [false, false]
	_run(double, 450, DT, func(s: RunSimulation) -> void:
		if not j[0] and s.orc.x + 44 >= 410:
			s.jump()
			j[0] = true
		elif j[0] and not j[1] and s.orc.vy <= 450:
			s.jump()
			j[1] = true)
	assert_eq([double.phase, double.lives], [P.FINISHED, 5])


func test_drop_under_low_ceiling_survives_but_jump_dies() -> void:  # caveLevel3DropOff_…
	var l := LevelFactory.level(2000, 1800)
	l.terrain = [LevelFactory.seg(0, 700, 120, 120), LevelFactory.seg(700, 2200, 0, 0)]
	l.ceilings = [LevelFactory.ceiling(480, 950, 236, 32)]
	var drop := RunSimulation.new(l, GameConfig.new())
	drop.start()
	_run(drop, 350)
	assert_eq([drop.phase, drop.lives], [P.FINISHED, 5])
	var jumper := RunSimulation.new(l, GameConfig.new())
	jumper.start()
	var done := [false]
	_run(jumper, 200, DT, func(s: RunSimulation) -> void:
		if not done[0] and s.orc.x >= 560:
			s.jump()
			done[0] = true)
	assert_eq([jumper.phase, jumper.lives, jumper.death_cause], [P.DYING, 4, HazardCheck.Kind.CEILING])


func test_falling_into_pit_dies() -> void:  # fallingIntoSpikePit_…
	var l := LevelFactory.level(7920, 7920)
	l.pits = [LevelFactory.pit(30, 92)]
	var sim := RunSimulation.new(l, ConfigFactory.config({"death_duration": 0.5}))
	sim.start()
	_run(sim, 20, 0.025)
	assert_eq([sim.phase, sim.lives, sim.death_cause], [P.DYING, 4, HazardCheck.Kind.PIT])
	assert_lt(sim.orc.y, 0.0)


func test_low_ceiling_single_ok_double_dies() -> void:  # caveOppressiveLowCeiling_…
	var l := LevelFactory.level(7920, 7920)
	l.ceilings = [LevelFactory.ceiling(0, 2500, 230, 32)]
	var cfg := ConfigFactory.config({"death_duration": 0.4})
	var single := RunSimulation.new(l, cfg)
	single.start()
	single.jump()
	for i in 30:
		single.step(0.025)
	assert_eq([single.phase, single.lives], [P.PLAYING, 5])
	var double := RunSimulation.new(l, cfg)
	double.start()
	double.jump()
	for i in 6:
		double.step(0.03)
	double.jump()
	_run(double, 15, 0.03)
	assert_eq([double.phase, double.lives], [P.DYING, 4])


func test_losing_last_life_game_over_and_new_run_is_clean() -> void:  # losingLastLife_…
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(50, 44, 50)]
	var cfg := ConfigFactory.config({"max_lives": 1, "death_duration": 0.25, "run_speed": 400.0})
	var sim := RunSimulation.new(l, cfg)
	sim.start()
	for i in 30:
		sim.step(0.04)
	assert_eq([sim.phase, sim.lives], [P.GAME_OVER, 0])
	var fresh := RunSimulation.new(l, cfg)
	assert_eq([fresh.phase, fresh.lives, fresh.orc.x, fresh.orc.y, fresh.orc.vx, fresh.orc.vy], [P.READY, 1, 0.0, 0.0, 0.0, 0.0])
	assert_null(fresh.active_tutorial)


func test_death_knockback() -> void:
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	_run(sim, 120)
	assert_eq([sim.orc.vx, sim.orc.vy], [0.0, 480.0])


func test_ceiling_death_knockback_is_downwards() -> void:
	var l := LevelFactory.level(7920, 7920)
	l.ceilings = [LevelFactory.ceiling(0, 2500, 150, 30)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	sim.jump()
	_run(sim, 60)
	assert_eq([sim.death_cause, sim.orc.vy], [HazardCheck.Kind.CEILING, -160.0])


func test_respawn_goes_to_countdown_then_playing() -> void:
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	var events: Array[RunEvent] = []
	for i in 400:
		events.append_array(sim.step(DT))
		if sim.phase == P.COUNTDOWN:
			break
	assert_eq([sim.phase, sim.lives, sim.orc.x], [P.COUNTDOWN, 4, 0.0])
	assert_almost_eq(sim.countdown_left, 1.5, 0.02)
	for i in 89:
		sim.step(DT)
	assert_eq(sim.phase, P.COUNTDOWN)
	for i in 2:
		events.append_array(sim.step(DT))
	assert_eq([sim.phase, sim.orc.vx], [P.PLAYING, 390.0])
	var kinds := events.map(func(e: RunEvent) -> RunEvent.Kind: return e.kind)
	assert_has(kinds, RunEvent.Kind.DIED)
	assert_has(kinds, RunEvent.Kind.RESPAWNED)
	assert_has(kinds, RunEvent.Kind.COUNTDOWN_FINISHED)


func test_game_over_event() -> void:
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(50, 44, 50)]
	var sim := RunSimulation.new(l, ConfigFactory.config({"max_lives": 1}))
	sim.start()
	var kinds: Array = []
	for i in 120:
		for e: RunEvent in sim.step(DT):
			kinds.append(e.kind)
	assert_has(kinds, RunEvent.Kind.GAME_OVER)
	assert_does_not_have(kinds, RunEvent.Kind.RESPAWNED)


func test_jump_ignored_outside_playing() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.jump()
	assert_eq([sim.phase, sim.orc.vy], [P.READY, 0.0])


func test_step_clamps_delta() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.start()
	sim.step(1.0)
	assert_almost_eq(sim.orc.x, 19.5, 0.001)  # 390 · 0,05


func test_orc_size_comes_from_config() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), ConfigFactory.config({"orc_width": 40.0}))
	assert_eq(sim.orc.width, 40.0)


func test_starts_on_ground_height() -> void:
	var l := LevelFactory.level(2000, 1800)
	l.terrain = [LevelFactory.seg(0, 700, 120, 120)]
	assert_eq(RunSimulation.new(l, GameConfig.new()).orc.y, 120.0)
