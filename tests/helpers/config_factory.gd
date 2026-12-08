class_name ConfigFactory
extends RefCounted
## Ayudante de test: GameConfig con valores cambiados.


static func config(overrides := {}) -> GameConfig:
	var c := GameConfig.new()
	for key: String in overrides:
		c.set(key, overrides[key])
	return c
