class_name HazardCheck
extends RefCounted
# Coordenadas de mundo: Y hacia arriba (ADR 0003).
## Detección de Peligros, con los márgenes de Kotlin (GameModels.kt).

enum Kind { NONE, OBSTACLE, STEP_WALL, PIT, CEILING }


static func is_over_pit(center_x: float, pits: Array[PitData]) -> bool:
	for p: PitData in pits:
		if center_x > p.x + 4.0 and center_x < p.x + p.width - 4.0:
			return true
	return false


## Peligro que toca el Orco, en orden CEILING, OBSTACLE, PIT. La pared de Escalón la detecta OrcPhysics.
static func check(orc: OrcState, level: LevelData) -> Kind:
	for c: CeilingData in level.ceilings:
		if _hits_ceiling(orc, c):
			return Kind.CEILING
	for o: ObstacleData in level.obstacles:
		if _hits_obstacle(orc, o):
			return Kind.OBSTACLE
	for p: PitData in level.pits:
		if _hits_spikes(orc, p):
			return Kind.PIT
	return Kind.NONE


static func _hits_obstacle(orc: OrcState, o: ObstacleData) -> bool:
	const INSET := 6.0
	return orc.x + INSET < o.x + o.width - INSET * 0.5 \
		and orc.x + orc.width - INSET > o.x + INSET * 0.5 \
		and orc.y + INSET < o.y + o.height - INSET * 0.5 \
		and orc.y + orc.height - INSET > o.y


static func _hits_spikes(orc: OrcState, p: PitData) -> bool:
	var spike_top := p.base_y - p.depth + p.spike_height
	var overlaps := orc.x + orc.width - 8.0 > p.x + 4.0 and orc.x + 8.0 < p.x + p.width - 4.0
	return overlaps and orc.y <= spike_top


static func _hits_ceiling(orc: OrcState, c: CeilingData) -> bool:
	var overlaps := orc.x + orc.width - 6.0 > c.start_x and orc.x + 6.0 < c.end_x
	return overlaps and orc.y + orc.height >= c.ceiling_y - c.stalactite_height
