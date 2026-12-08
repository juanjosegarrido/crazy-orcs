extends GutTest

var lvl: LevelData


func before_all() -> void:
	lvl = load("res://mundos/tierras_toxicas/niveles/nivel_01.tres")


func test_structure() -> void:  # parte de Tierras Tóxicas 1 de allSevenLevels_haveExpectedStructure…
	assert_eq([lvl.obstacles.size(), lvl.pits.size(), lvl.tutorial.size(), lvl.terrain.size()], [2, 2, 4, 2])
	assert_eq([lvl.pits[0].is_long, lvl.pits[1].is_long], [false, true])
	assert_gte(lvl.obstacles[0].x - lvl.tutorial[0].trigger_x, 380.0)
	assert_gte(lvl.pits[0].x - lvl.tutorial[1].trigger_x, 380.0)
	assert_gte(lvl.pits[1].x - lvl.tutorial[2].trigger_x, 380.0)
	assert_gt(lvl.terrain[1].start_y - lvl.terrain[0].end_y, 10.0)
	assert_gte(lvl.terrain[1].start_x - lvl.tutorial[3].trigger_x, 380.0)
	assert_eq(lvl.tutorial[0].title, "SALTO BÁSICO")
	assert_eq(lvl.tutorial[3].message, "¡Escalón vertical en el terreno! Salta antes de llegar al muro o chocarás contra él.")


func test_completable_without_damage() -> void:
	var sim := RunSimulation.new(lvl, GameConfig.new())
	sim.start()
	Autopilot.play(sim)
	assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5])
