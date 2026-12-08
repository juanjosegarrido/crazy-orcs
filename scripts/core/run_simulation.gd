class_name RunSimulation
extends RefCounted
# Coordenadas de mundo: Y hacia arriba (ADR 0003).
## La Partida (ADR 0004): física, Peligros, Vidas, Muerte, Cuenta atrás y Meta.
## Las escenas solo dan órdenes, llaman a step() y leen el estado.

enum Phase { READY, COUNTDOWN, PLAYING, PAUSED, TUTORIAL_PAUSED, DYING, GAME_OVER, FINISHED }

var level: LevelData
var config: GameConfig
var phase: Phase = Phase.READY
var orc: OrcState
var lives: int
var countdown_left: float = 0.0
var death_progress: float = 0.0
var death_cause: HazardCheck.Kind = HazardCheck.Kind.NONE
var active_tutorial: TutorialTriggerData = null
## Avance hacia la Meta, 0..1; vale 1 al cruzarla (docs/paridad.md).
var advance: float:
	get:
		if phase == Phase.FINISHED:
			return 1.0
		var span := level.finish.x - orc.width
		return clampf(orc.x / span, 0.0, 1.0) if span > 0.0 else 0.0

var _terrain: TerrainProfile
var _death_timer: float = 0.0
var _phase_before_pause: Phase = Phase.READY
var _shown_tutorials: Dictionary = {}  # se conserva toda la Partida, también tras morir


func _init(lvl: LevelData, cfg: GameConfig) -> void:
	level = lvl
	config = cfg
	lives = cfg.max_lives
	_terrain = TerrainProfile.new(lvl.terrain)
	_place_at_start()


func start() -> void:
	if phase != Phase.READY:
		return
	phase = Phase.PLAYING
	orc.vx = config.run_speed


func jump() -> void:
	if phase != Phase.PLAYING:
		return
	OrcPhysics.try_jump(orc, config)


## Pausa desde PLAYING, COUNTDOWN, TUTORIAL_PAUSED o DYING; resume() vuelve a la fase previa.
func pause() -> void:
	if phase in [Phase.PLAYING, Phase.COUNTDOWN, Phase.TUTORIAL_PAUSED, Phase.DYING]:
		_phase_before_pause = phase
		phase = Phase.PAUSED


func resume() -> void:
	if phase == Phase.PAUSED:
		phase = _phase_before_pause


func dismiss_tutorial() -> void:
	if phase == Phase.TUTORIAL_PAUSED:
		active_tutorial = null
		phase = Phase.PLAYING


func ground_at(x: float) -> float:
	return _terrain.ground_height_at(x)


func step(delta: float) -> Array[RunEvent]:
	var events: Array[RunEvent] = []
	var dt := minf(delta, config.max_step_delta)
	if dt <= 0.0:
		return events
	match phase:
		Phase.PLAYING:
			_step_playing(dt, events)
		Phase.DYING:
			_step_dying(dt, events)
		Phase.COUNTDOWN:
			_step_countdown(dt, events)
	return events


func _step_playing(dt: float, events: Array[RunEvent]) -> void:
	var hit_step := OrcPhysics.integrate(orc, dt, config, _terrain, level.pits)
	var hazard := HazardCheck.check(orc, level)
	if hazard != HazardCheck.Kind.CEILING and hit_step:
		hazard = HazardCheck.Kind.STEP_WALL
	if hazard != HazardCheck.Kind.NONE:
		_die(hazard, events)
		return
	if orc.x + orc.width >= level.finish.x:
		orc.x = maxf(level.finish.x - orc.width, 0.0)
		orc.vx = 0.0
		phase = Phase.FINISHED
		events.append(RunEvent.make(RunEvent.Kind.FINISHED))
		return
	for t: TutorialTriggerData in level.tutorial:
		if not _shown_tutorials.has(t.id) and orc.x >= t.trigger_x:
			_shown_tutorials[t.id] = true
			active_tutorial = t
			phase = Phase.TUTORIAL_PAUSED
			events.append(RunEvent.make(RunEvent.Kind.TUTORIAL_SHOWN, t))
			return


func _die(cause: HazardCheck.Kind, events: Array[RunEvent]) -> void:
	lives = maxi(lives - 1, 0)
	death_cause = cause
	_death_timer = 0.0
	death_progress = 0.0
	orc.vx = 0.0
	orc.vy = -160.0 if cause == HazardCheck.Kind.CEILING else 480.0
	orc.grounded = false
	active_tutorial = null
	phase = Phase.DYING
	events.append(RunEvent.make(RunEvent.Kind.DIED, cause))


func _step_dying(dt: float, events: Array[RunEvent]) -> void:
	_death_timer += dt
	death_progress = clampf(_death_timer / config.death_duration, 0.0, 1.0)
	if _death_timer >= config.death_duration:
		if lives > 0:
			_place_at_start()
			countdown_left = config.countdown_duration
			phase = Phase.COUNTDOWN
			events.append(RunEvent.make(RunEvent.Kind.RESPAWNED))
		else:
			phase = Phase.GAME_OVER
			events.append(RunEvent.make(RunEvent.Kind.GAME_OVER))
		return
	orc.vy += config.gravity * dt
	var floor_y := ground_at(orc.x + orc.width * 0.5)
	orc.y = maxf(orc.y + orc.vy * dt, floor_y - orc.height * 0.8)
	orc.anim_time += dt


func _step_countdown(dt: float, events: Array[RunEvent]) -> void:
	countdown_left -= dt
	if countdown_left <= 0.0:
		countdown_left = 0.0
		phase = Phase.PLAYING
		orc.vx = config.run_speed
		events.append(RunEvent.make(RunEvent.Kind.COUNTDOWN_FINISHED))


func _place_at_start() -> void:
	orc = OrcState.new()
	orc.width = config.orc_width
	orc.height = config.orc_height
	orc.y = ground_at(config.orc_width * 0.5)
	death_progress = 0.0
	death_cause = HazardCheck.Kind.NONE
	active_tutorial = null
