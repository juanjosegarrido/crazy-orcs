class_name RunEvent
extends RefCounted
## Algo que ha pasado en un paso de la Partida, para que la presentación reaccione.

enum Kind { DIED, RESPAWNED, COUNTDOWN_FINISHED, TUTORIAL_SHOWN, FINISHED, GAME_OVER }

var kind: Kind
var data: Variant


static func make(k: Kind, d: Variant = null) -> RunEvent:
	var e := RunEvent.new()
	e.kind = k
	e.data = d
	return e
