class_name OrcPose
extends RefCounted
## Pose del Orco para dibujarlo: correr, saltar (con giro en el Doble salto) o morir.

enum Kind { RUN, JUMP, DEATH }

var kind: Kind = Kind.RUN
var anim_time: float = 0.0
var death_progress: float = 0.0
var double_jump: bool = false
