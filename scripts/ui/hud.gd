extends Control
## HUD de la Partida: Pausa, Vidas y "{Nivel} • META: X%" con su barra (GameScreen.kt; Pausa en vez de Menú).

signal pause_pressed

var _level_name := ""


func _ready() -> void:
	%PauseButton.pressed.connect(pause_pressed.emit)


func show_run(level: LevelData, model: OrcModelData, skin: SkinData) -> void:
	_level_name = level.display_name
	%Lives.show_avatar(model, skin)


func update_run(lives: int, advance: float) -> void:
	%Lives.set_lives(lives)
	var pct := roundi(advance * 100.0)
	%LevelLabel.text = "%s • META: %d%%" % [_level_name, pct]
	%AdvanceBar.value = pct
