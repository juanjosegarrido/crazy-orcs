extends GutTest

const PATH := "res://mundos/tierras_toxicas/niveles/nivel_02.tres"
const EXPECT := [1, 7, 2, 2, 0]  # tramos, obstáculos, fosos cortos, fosos largos, techos


func test_structure() -> void:
	var l: LevelData = load(PATH)
	var short := l.pits.filter(func(p: PitData) -> bool: return not p.is_long).size()
	assert_eq([l.terrain.size(), l.obstacles.size(), short, l.pits.size() - short, l.ceilings.size()], EXPECT)


func test_completable_without_damage() -> void:
	var sim := RunSimulation.new(load(PATH), GameConfig.new())
	sim.start()
	Autopilot.play(sim)
	assert_eq([sim.phase, sim.lives], [RunSimulation.Phase.FINISHED, 5])
