class_name DrawProbe
extends Node2D
## Ayudante de test: ejecuta un painter dentro de _draw() y marca si terminó sin error.

var paint: Callable
var drawn := false


func _draw() -> void:
	paint.call(self)
	drawn = true
