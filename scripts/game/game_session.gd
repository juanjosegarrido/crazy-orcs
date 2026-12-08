extends Node
## Escena de Partida (docs/arquitectura.md §7). Dueña del RunSimulation: lo avanza en
## _physics_process, le pasa la entrada, reparte el estado a vistas, HUD y overlays, y
## traduce los botones en órdenes al simulador o al SceneRouter. No decide reglas.

signal run_event(e: RunEvent)

const P := RunSimulation.Phase

var world_id: StringName = &"tierras_toxicas"
var number: int = 1
var sim: RunSimulation

@onready var _level_view: LevelView = %LevelView
@onready var _orc_view: OrcView = %OrcView
@onready var _camera: CameraRig = %Camera
@onready var _touch: TouchZones = %TouchZones
@onready var _backdrop: BackdropView = %Backdrop
@onready var _tap_feedback: TapFeedback = %TapFeedback
@onready var _hud: Control = %HUD
@onready var _ready_panel: Control = %ReadyPanel
@onready var _countdown: Control = %Countdown
@onready var _pause_panel: Control = %PausePanel
@onready var _tutorial_panel: Control = %TutorialPanel
@onready var _finished_panel: Control = %FinishedPanel
@onready var _game_over_panel: Control = %GameOverPanel


func setup(params: Dictionary) -> void:
	world_id = params.get("world_id", world_id)
	number = params.get("number", number)


func _ready() -> void:
	_touch.jump_pressed.connect(on_tap.bind(&"jump"))
	_touch.ability_pressed.connect(on_tap.bind(&"ability"))
	_touch.jump_tapped.connect(_on_jump_tapped)
	_hud.pause_pressed.connect(func() -> void: sim.pause())
	_ready_panel.start_pressed.connect(func() -> void: sim.start())
	_tutorial_panel.dismissed.connect(func() -> void: sim.dismiss_tutorial())
	_pause_panel.resume_pressed.connect(func() -> void: sim.resume())
	for panel: Control in [_pause_panel, _finished_panel, _game_over_panel]:
		panel.retry_pressed.connect(_retry)
		panel.levels_pressed.connect(SceneRouter.back)
	_pause_panel.menu_pressed.connect(SceneRouter.reset_to.bind(&"main_menu", {}))
	_finished_panel.next_pressed.connect(_next_level)
	_new_run()


func _new_run() -> void:
	var level := _level()
	sim = RunSimulation.new(level, GameState.catalog.config)
	_level_view.show_level(level, world_id)
	_backdrop.show_world(world_id)
	var model := GameState.progress.active_model()
	var skin := GameState.progress.skin_for(model.id)
	_orc_view.show_avatar(model, skin)
	_hud.show_run(level, model, skin)
	_ready_panel.show_for(model.display_name, level.display_name)
	_camera.snap(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5))


func _level() -> LevelData:
	return GameState.catalog.world(world_id).level(number)


func _physics_process(delta: float) -> void:
	for e: RunEvent in sim.step(delta):
		match e.kind:
			RunEvent.Kind.FINISHED:
				GameState.complete_level(world_id, number)
			RunEvent.Kind.RESPAWNED:
				_camera.snap(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5))
		run_event.emit(e)
	if sim.phase == P.PLAYING:
		_camera.follow(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5), delta)


func _process(_delta: float) -> void:
	_orc_view.update_pose(sim.orc, sim.phase, sim.death_progress)
	var vp := get_viewport().get_visible_rect().size
	_level_view.follow(Rect2(_camera.position - vp / (2.0 * _camera.zoom), vp / _camera.zoom))
	_backdrop.update_camera(sim.orc.x, _camera.cam_y)
	_hud.update_run(sim.lives, sim.advance)
	_sync_overlays()


func _sync_overlays() -> void:
	_ready_panel.visible = sim.phase == P.READY
	_countdown.visible = sim.phase == P.COUNTDOWN
	if _countdown.visible:
		_countdown.show_left(sim.countdown_left, sim.config.countdown_duration)
	_pause_panel.visible = sim.phase == P.PAUSED
	var tutorial := sim.phase == P.TUTORIAL_PAUSED and sim.active_tutorial != null
	if tutorial and not _tutorial_panel.visible:
		_tutorial_panel.show_trigger(sim.active_tutorial)
	_tutorial_panel.visible = tutorial
	var finished := sim.phase == P.FINISHED
	if finished and not _finished_panel.visible:
		var model := GameState.progress.active_model()
		_finished_panel.show_result(model.display_name, sim.level.display_name,
			GameState.catalog.world(world_id).level(number + 1) != null)
	_finished_panel.visible = finished
	_game_over_panel.visible = sim.phase == P.GAME_OVER


## Toques del área de juego. Solo saltan en PLAYING; el toque que cierra un Aviso no salta.
func on_tap(kind: StringName) -> void:
	match sim.phase:
		P.PLAYING:
			if kind == &"jump":
				sim.jump()
		P.TUTORIAL_PAUSED:
			sim.dismiss_tutorial()


## Botón Atrás (regla 14). true si la Partida lo ha resuelto.
func handle_back() -> bool:
	match sim.phase:
		P.PLAYING, P.COUNTDOWN, P.TUTORIAL_PAUSED:
			sim.pause()
			return true
		P.PAUSED:
			sim.resume()
			return true
	return false


func _retry() -> void:
	SceneRouter.replace(&"game", {"world_id": world_id, "number": number})


func _next_level() -> void:
	SceneRouter.replace(&"game", {"world_id": world_id, "number": number + 1})


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if sim != null:
			sim.pause()


func _on_jump_tapped(screen_pos: Vector2) -> void:
	if sim.phase == P.PLAYING:
		_tap_feedback.show_at(screen_pos)
