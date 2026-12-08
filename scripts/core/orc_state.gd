class_name OrcState
extends RefCounted
# Coordenadas de mundo: Y hacia arriba (ADR 0003).
## Estado físico del Orco. `x`, `y` es la esquina inferior izquierda.

var x: float = 0.0
var y: float = 0.0
var vx: float = 0.0
var vy: float = 0.0
var anim_time: float = 0.0
var width: float = 44.0
var height: float = 52.0
var grounded: bool = true
var jumps_used: int = 0
## Solo tras un Salto desde el suelo existe el Doble salto (docs/paridad.md).
var jumped_from_ground: bool = false
