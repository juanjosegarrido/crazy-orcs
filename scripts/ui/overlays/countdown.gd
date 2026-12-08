extends Control
## Cuenta atrás 3-2-1 tras una Muerte (docs/paridad.md).


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_left(left: float, total: float) -> void:
	%Number.text = str(clampi(ceili(left / (total / 3.0)), 1, 3))
