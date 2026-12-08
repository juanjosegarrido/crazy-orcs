extends GutTest

const P := RunSimulation.Phase
var tt1: LevelData


func before_all() -> void:
	tt1 = load("res://mundos/tierras_toxicas/niveles/nivel_01.tres")


func test_tutorial_pauses_with_runway() -> void:  # tutorialTrigger_…
	var sim := RunSimulation.new(tt1, GameConfig.new())
	sim.start()
	var steps := 0
	while sim.phase == P.PLAYING and steps < 200:
		sim.step(1.0 / 60.0)
		steps += 1
	assert_eq(sim.phase, P.TUTORIAL_PAUSED)
	assert_not_null(sim.active_tutorial)
	var x := sim.orc.x
	assert_gt(tt1.obstacles[0].x - (x + 44.0), 300.0)
	sim.jump()
	for i in 10:
		sim.step(0.03)
	assert_eq([sim.phase, sim.orc.x], [P.TUTORIAL_PAUSED, x])
	sim.dismiss_tutorial()
	assert_eq(sim.phase, P.PLAYING)
	assert_null(sim.active_tutorial)
	for i in 36:
		sim.step(1.0 / 60.0)
	assert_eq(sim.phase, P.PLAYING)
	assert_gt(sim.orc.x, x + 200.0)


func test_tutorial_shown_event() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new())
	sim.start()
	var shown: Array = []
	while sim.phase == P.PLAYING:
		for e: RunEvent in sim.step(1.0 / 60.0):
			if e.kind == RunEvent.Kind.TUTORIAL_SHOWN:
				shown.append(e.data)
	assert_eq(shown, [sim.active_tutorial])


func test_each_tutorial_once_per_run_even_after_death() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new())
	sim.start()
	var shown := 0
	for i in 2000:  # sin saltar: muere en el tronco, reaparece y vuelve a morir
		if sim.phase == P.TUTORIAL_PAUSED:
			sim.dismiss_tutorial()
		for e: RunEvent in sim.step(1.0 / 60.0):
			if e.kind == RunEvent.Kind.TUTORIAL_SHOWN:
				shown += 1
		if sim.lives <= 3:
			break
	assert_eq(sim.lives, 3)
	assert_eq(shown, 1)


func test_new_run_shows_tutorials_again() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new())
	sim.start()
	while sim.phase == P.PLAYING:
		sim.step(1.0 / 60.0)
	var again := RunSimulation.new(tt1, GameConfig.new())
	again.start()
	while again.phase == P.PLAYING:
		again.step(1.0 / 60.0)
	assert_eq(again.phase, P.TUTORIAL_PAUSED)


func test_pause_from_tutorial_returns_to_tutorial() -> void:
	var sim := RunSimulation.new(tt1, GameConfig.new())
	sim.start()
	while sim.phase == P.PLAYING:
		sim.step(1.0 / 60.0)
	sim.pause()
	sim.resume()
	assert_eq(sim.phase, P.TUTORIAL_PAUSED)
