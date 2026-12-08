class_name OrcPhysics
extends RefCounted
# Coordenadas de mundo: Y hacia arriba (ADR 0003).
## Movimiento del Orco: gravedad, Cuestas, aterrizaje y saltos (GameEngine.kt, validado en el prototipo).

enum Jump { NONE, JUMP, DOUBLE }


## Salto desde el suelo (960) o Doble salto (880). Sin Salto desde el suelo no hay salto en el aire.
static func try_jump(orc: OrcState, cfg: GameConfig) -> Jump:
	if orc.grounded:
		orc.vy = cfg.jump_velocity
		orc.grounded = false
		orc.jumps_used = 1
		orc.jumped_from_ground = true
		return Jump.JUMP
	if orc.jumped_from_ground and orc.jumps_used < cfg.max_jumps:
		orc.vy = cfg.double_jump_velocity
		orc.jumps_used += 1
		return Jump.DOUBLE
	return Jump.NONE


## Avanza el Orco un paso. Devuelve true si choca con la pared de un Escalón.
static func integrate(orc: OrcState, dt: float, cfg: GameConfig, terrain: TerrainProfile, pits: Array[PitData]) -> bool:
	var next_x := orc.x + orc.vx * dt
	var next_vy := orc.vy + cfg.gravity * dt
	var next_y := orc.y + next_vy * dt
	var landed := false

	var hit_step := terrain.step_wall_hit(orc.y, next_x, next_y, orc.width)
	var over_pit := HazardCheck.is_over_pit(next_x + orc.width * 0.5, pits)

	if not over_pit and not hit_step:
		var center_ground := terrain.ground_height_at(next_x + orc.width * 0.5)
		var front_ground := terrain.ground_height_at(next_x + orc.width - 10.0)
		var reach := center_ground
		if front_ground > center_ground and orc.y >= front_ground - 9.0:
			reach = front_ground
		var max_slope_step := maxf(orc.vx * dt * 0.75, 10.0)
		if orc.grounded and next_vy <= 0.0 and absf(reach - orc.y) <= max_slope_step:
			landed = true  # seguimiento de Cuestas
		elif orc.y >= reach - 9.0 and next_y <= reach and next_vy <= 0.0:
			landed = true  # aterrizaje con tolerancia de 9 u
		if landed:
			next_y = reach
			next_vy = 0.0

	orc.x = next_x
	orc.y = next_y
	orc.vy = next_vy
	orc.grounded = landed
	if landed:
		orc.jumps_used = 0
		orc.jumped_from_ground = false
	orc.anim_time += dt
	return hit_step
