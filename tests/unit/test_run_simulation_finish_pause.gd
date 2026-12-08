extends GutTest

const P := RunSimulation.Phase


func test_reaching_finish_stops_and_marks_finished() -> void:  # reachingFinishLine_…
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), ConfigFactory.config({"orc_width": 40.0, "run_speed": 500.0}))
	sim.start()
	var finished := false
	for i in 200:
		for e: RunEvent in sim.step(0.04):
			finished = finished or e.kind == RunEvent.Kind.FINISHED
	assert_eq([sim.phase, sim.orc.vx, sim.orc.x, finished], [P.FINISHED, 0.0, 1960.0, true])


func test_advance_reaches_100() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 1044), GameConfig.new())
	assert_eq(sim.advance, 0.0)
	sim.orc.x = 500.0
	assert_almost_eq(sim.advance, 0.5, 0.0001)
	sim.orc.x = 0.0
	sim.start()
	for i in 400:
		sim.step(1.0 / 60.0)
	assert_eq([sim.phase, sim.advance], [P.FINISHED, 1.0])


func test_death_wins_over_finish_same_frame() -> void:
	var l := LevelFactory.level(1000, 500)
	l.obstacles = [LevelFactory.obstacle(455, 40, 50)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	sim.orc.x = 452.0
	sim.step(1.0 / 60.0)
	assert_eq(sim.phase, P.DYING)


func test_pause_and_resume_restore_phase() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.pause()
	assert_eq(sim.phase, P.READY)  # en READY no hay Pausa
	sim.start()
	sim.step(0.1)
	sim.pause()
	var x := sim.orc.x
	for i in 10:
		sim.step(0.05)
	assert_eq([sim.phase, sim.orc.x], [P.PAUSED, x])
	sim.jump()
	assert_eq(sim.orc.vy, 0.0)
	sim.resume()
	assert_eq(sim.phase, P.PLAYING)


func test_pause_during_countdown_keeps_time_left() -> void:
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	while sim.phase != P.COUNTDOWN:
		sim.step(1.0 / 60.0)
	for i in 10:
		sim.step(0.05)
	sim.pause()
	sim.step(0.05)
	sim.resume()
	assert_eq(sim.phase, P.COUNTDOWN)
	assert_almost_eq(sim.countdown_left, 1.0, 0.02)


func test_resume_without_pause_does_nothing() -> void:
	var sim := RunSimulation.new(LevelFactory.level(2000, 2000), GameConfig.new())
	sim.start()
	sim.resume()
	assert_eq(sim.phase, P.PLAYING)


func test_pause_while_dying_freezes_and_resumes() -> void:  # revisión final I2
	var l := LevelFactory.level(7920, 7920)
	l.obstacles = [LevelFactory.obstacle(100, 44, 50)]
	var sim := RunSimulation.new(l, GameConfig.new())
	sim.start()
	while sim.phase != P.DYING:
		sim.step(1.0 / 60.0)
	sim.pause()
	var progress := sim.death_progress
	for i in 40:
		sim.step(0.05)
	assert_eq([sim.phase, sim.death_progress], [P.PAUSED, progress])
	sim.resume()
	assert_eq(sim.phase, P.DYING)
