extends Node
## Escena de Partida (docs/arquitectura.md §7). Dueña del RunSimulation: lo avanza en
## _physics_process, le pasa la entrada y reparte el estado a las vistas. No decide reglas.

signal run_event(e: RunEvent)

var world_id: StringName = &"tierras_toxicas"
var number: int = 1
var sim: RunSimulation

@onready var _level_view: LevelView = %LevelView
@onready var _orc_view: OrcView = %OrcView
@onready var _camera: CameraRig = %Camera
@onready var _touch: TouchZones = %TouchZones
@onready var _debug: Label = %DebugLabel
@onready var _backdrop: BackdropView = %Backdrop
@onready var _tap_feedback: TapFeedback = %TapFeedback


func setup(params: Dictionary) -> void:
	world_id = params.get("world_id", world_id)
	number = params.get("number", number)


func _ready() -> void:
	_touch.jump_pressed.connect(on_tap.bind(&"jump"))
	_touch.ability_pressed.connect(on_tap.bind(&"ability"))
	_touch.jump_tapped.connect(_on_jump_tapped)
	_new_run()


func _new_run() -> void:
	var level := GameState.catalog.world(world_id).level(number)
	sim = RunSimulation.new(level, GameState.catalog.config)
	_level_view.show_level(level, world_id)
	_backdrop.show_world(world_id)
	var model := GameState.progress.active_model()
	_orc_view.show_avatar(model, GameState.progress.skin_for(model.id))
	_camera.snap(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5))


func _physics_process(delta: float) -> void:
	for e: RunEvent in sim.step(delta):
		match e.kind:
			RunEvent.Kind.FINISHED:
				GameState.complete_level(world_id, number)
			RunEvent.Kind.RESPAWNED:
				_camera.snap(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5))
		run_event.emit(e)
	if sim.phase == RunSimulation.Phase.PLAYING:
		_camera.follow(sim.orc.x, sim.ground_at(sim.orc.x + sim.orc.width * 0.5), delta)


func _process(_delta: float) -> void:
	_orc_view.update_pose(sim.orc, sim.phase, sim.death_progress)
	var vp := get_viewport().get_visible_rect().size
	_level_view.follow(Rect2(_camera.position - vp / (2.0 * _camera.zoom), vp / _camera.zoom))
	_backdrop.update_camera(sim.orc.x, _camera.cam_y)
	_debug.text = "%s · Vidas %d · META %d%%" % [RunSimulation.Phase.keys()[sim.phase], sim.lives, roundi(sim.advance * 100.0)]


func on_tap(kind: StringName) -> void:
	match sim.phase:
		RunSimulation.Phase.READY:
			sim.start()
		RunSimulation.Phase.PLAYING:
			if kind == &"jump":
				sim.jump()
		RunSimulation.Phase.TUTORIAL_PAUSED:
			sim.dismiss_tutorial()  # el toque que cierra el Aviso no salta
		RunSimulation.Phase.PAUSED:
			sim.resume()  # provisional hasta los overlays (H5)
		RunSimulation.Phase.FINISHED, RunSimulation.Phase.GAME_OVER:
			_new_run()  # provisional hasta los overlays (H5)


## Botón Atrás (regla 14). true si la Partida lo ha resuelto.
func handle_back() -> bool:
	match sim.phase:
		RunSimulation.Phase.PLAYING, RunSimulation.Phase.COUNTDOWN, RunSimulation.Phase.TUTORIAL_PAUSED:
			sim.pause()
			return true
		RunSimulation.Phase.PAUSED:
			sim.resume()
			return true
	return false


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if sim != null:
			sim.pause()


func _on_jump_tapped(screen_pos: Vector2) -> void:
	if sim.phase == RunSimulation.Phase.PLAYING:
		_tap_feedback.show_at(screen_pos)
