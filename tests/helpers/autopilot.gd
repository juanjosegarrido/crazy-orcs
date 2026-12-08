class_name Autopilot
extends RefCounted
## Ayudante de test: piloto automático de allSevenLevels_areFullyPlayable… (GameEngineTest.kt),
## con las mismas distancias de disparo. Cierra los Avisos de tutorial.


static func play(sim: RunSimulation, max_steps := 4500) -> void:
	var dt := 1.0 / 60.0
	var pending_double := false
	var early_double_for_tall := false
	var steps := 0
	while steps < max_steps:
		if sim.phase == RunSimulation.Phase.TUTORIAL_PAUSED:
			sim.dismiss_tutorial()
		if sim.phase != RunSimulation.Phase.PLAYING:
			return
		var orc := sim.orc
		var front := orc.x + orc.width
		var obstacle: ObstacleData = null
		for o: ObstacleData in sim.level.obstacles:
			var trigger_range := 110.0 if o.height >= 140.0 else 55.0
			if o.x >= orc.x and o.x - front <= trigger_range:
				obstacle = o
				break
		var short_pit := false
		var long_pit := false
		for p: PitData in sim.level.pits:
			if not p.is_long and p.x >= orc.x - 10.0 and p.x - front <= 25.0:
				short_pit = true
			if p.is_long and p.x >= orc.x - 10.0 and p.x - front <= 30.0:
				long_pit = true
		var step_ahead := false
		var t := sim.level.terrain
		for i in range(t.size() - 1):
			if t[i + 1].start_y - t[i].end_y > 10.0 and t[i + 1].start_x >= orc.x and t[i + 1].start_x - front <= 42.0:
				step_ahead = true
				break
		var is_tall := obstacle != null and obstacle.height >= 140.0
		if orc.grounded and (obstacle != null or short_pit or long_pit or step_ahead):
			sim.jump()
			pending_double = is_tall or long_pit
			early_double_for_tall = is_tall
		elif not orc.grounded and pending_double and orc.jumps_used == 1:
			var trigger_vy := 450.0 if early_double_for_tall else 60.0
			if orc.vy <= trigger_vy:
				sim.jump()
				pending_double = false
				early_double_for_tall = false
		sim.step(dt)
		steps += 1
