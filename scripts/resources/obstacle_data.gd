class_name ObstacleData
extends Resource
## Obstáculo apoyado en el suelo. `y` es su base. Y hacia arriba (ADR 0003).

enum Visual { CUT_LOG, MOSSY_STONE, CAVE_BOULDER, STALAGMITE }

@export var id: StringName
@export var x: float
@export var y: float
@export var width: float
@export var height: float
@export var visual: Visual = Visual.CUT_LOG
