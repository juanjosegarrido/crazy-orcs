class_name GameConfig
extends Resource
## Parámetros físicos y de reglas (GameConfig de Kotlin). Unidades de mundo, Y hacia arriba.

@export var orc_width: float = 44.0
@export var orc_height: float = 52.0
@export var run_speed: float = 390.0
@export var gravity: float = -3400.0
@export var jump_velocity: float = 960.0
@export var double_jump_velocity: float = 880.0
@export var max_jumps: int = 2
@export var max_lives: int = 5
@export var death_duration: float = 0.72
@export var countdown_duration: float = 1.5
@export var finish_width: float = 36.0
@export var finish_height: float = 150.0
@export var max_step_delta: float = 0.05
