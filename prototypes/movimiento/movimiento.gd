extends Node2D
## PROTOTIPO DESECHABLE (paso 5 de docs/migracion-kotlin.md).
## Pregunta: ¿el movimiento del Orco (carrera, salto, doble salto) se siente bien en el móvil?
## No se promociona a producción: lo validado se reescribe en scripts/core/ con tests.
##
## Física en coordenadas Kotlin (Y hacia arriba, suelo en 0, gravedad negativa), como en
## ADR 0003; solo to_view() invierte la Y para dibujar. Valores de GameConfig de Kotlin.

enum Phase { READY, COUNTDOWN, PLAYING, DYING, FINISHED }

# --- GameConfig de kotlin-original (ajustables en el inspector) ---
@export var run_speed: float = 390.0
@export var gravity: float = -3400.0
@export var jump_velocity: float = 960.0
@export var double_jump_velocity: float = 880.0
@export var countdown_duration: float = 1.5
const ORC_W: float = 44.0
const ORC_H: float = 52.0
const MAX_JUMPS: int = 2
const DEATH_DURATION: float = 0.72
const MAX_DT: float = 0.05

# --- Nivel de prueba (posiciones de Tierras Tóxicas 1) ---
const TERRAIN: Array[Array] = [  # [start_x, end_x, start_y, end_y]
	[-800.0, 5200.0, 0.0, 0.0],
	[5200.0, 7200.0, 52.0, 52.0],  # Escalón de +52 en x = 5200
]
const LOG: Rect2 = Rect2(1520.0, 0.0, 50.0, 68.0)  # x, y (base), ancho, alto
const PIT_X: float = 2670.0
const PIT_W: float = 122.0
const PIT_DEPTH: float = 54.0
const SPIKE_H: float = 26.0
const FINISH_X: float = 6400.0

var phase: Phase = Phase.READY
var x: float = 0.0
var y: float = 0.0
var vx: float = 0.0
var vy: float = 0.0
var grounded: bool = true
var jumps_used: int = 0
var jumped_from_ground: bool = false
var timer: float = 0.0
var cam_y: float = 0.0
var deaths: int = 0
var last_death: String = "-"
var jumps_total: int = 0

var _camera: Camera2D
var _label: Label


func _ready() -> void:
	_camera = Camera2D.new()
	add_child(_camera)
	_camera.make_current()
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	_label = Label.new()
	_label.position = Vector2(16.0, 12.0)
	_label.add_theme_font_size_override("font_size", 20)  # prototipo: fuera del theme a propósito
	layer.add_child(_label)
	_respawn(Phase.READY)


func _respawn(next_phase: Phase) -> void:
	x = 0.0
	y = _ground_at(ORC_W * 0.5)
	vx = 0.0
	vy = 0.0
	grounded = true
	jumps_used = 0
	jumped_from_ground = false
	cam_y = y * 0.68
	timer = 0.0
	phase = next_phase


# ------------------------------------------------------------------ entrada

func _unhandled_input(event: InputEvent) -> void:
	var pressed: bool = false
	if event is InputEventKey:
		var key: InputEventKey = event
		pressed = key.pressed and not key.echo and key.keycode == KEY_SPACE
	elif event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event
		pressed = touch.pressed and touch.position.x >= get_viewport_rect().size.x * 0.5
	elif event is InputEventMouseButton and not DisplayServer.is_touchscreen_available():
		var mouse: InputEventMouseButton = event
		pressed = mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT \
			and mouse.position.x >= get_viewport_rect().size.x * 0.5
	if not pressed:
		return
	match phase:
		Phase.READY:
			phase = Phase.PLAYING
			vx = run_speed
		Phase.PLAYING:
			_jump()
		Phase.FINISHED:
			_respawn(Phase.READY)


func _jump() -> void:
	if grounded:
		vy = jump_velocity
		grounded = false
		jumps_used = 1
		jumped_from_ground = true
		jumps_total += 1
	elif jumped_from_ground and jumps_used < MAX_JUMPS:
		# Regla nueva de la paridad: sin Salto desde el suelo no hay salto en el aire.
		vy = double_jump_velocity
		jumps_used += 1
		jumps_total += 1


# ------------------------------------------------------------------ física

func _physics_process(delta: float) -> void:
	var dt: float = minf(delta, MAX_DT)
	match phase:
		Phase.COUNTDOWN:
			timer += dt
			if timer >= countdown_duration:
				phase = Phase.PLAYING
				vx = run_speed
		Phase.PLAYING:
			_step_playing(dt)
		Phase.DYING:
			_step_dying(dt)
	_update_camera(dt)


func _step_playing(dt: float) -> void:
	var nx: float = x + vx * dt
	var nvy: float = vy + gravity * dt
	var ny: float = y + nvy * dt
	var next_grounded: bool = false
	var final_vy: float = nvy

	var hit_step: bool = _step_wall_hit(nx, ny)
	var center_x: float = nx + ORC_W * 0.5
	var over_pit: bool = center_x > PIT_X + 4.0 and center_x < PIT_X + PIT_W - 4.0

	if not over_pit and not hit_step:
		var center_ground: float = _ground_at(nx + ORC_W * 0.5)
		var front_ground: float = _ground_at(nx + ORC_W - 10.0)
		var reach: float = center_ground
		if front_ground > center_ground and y >= front_ground - 9.0:
			reach = front_ground
		var max_slope: float = maxf(vx * dt * 0.75, 10.0)
		if grounded and nvy <= 0.0 and absf(reach - y) <= max_slope:
			ny = reach
			final_vy = 0.0
			next_grounded = true
		elif y >= reach - 9.0 and ny <= reach and nvy <= 0.0:
			ny = reach
			final_vy = 0.0
			next_grounded = true

	x = nx
	y = ny
	vy = final_vy
	grounded = next_grounded
	if grounded:
		jumps_used = 0
		jumped_from_ground = false

	var cause: String = ""
	if hit_step:
		cause = "pared del escalón"
	elif _hits_log():
		cause = "tronco"
	elif _hits_spikes():
		cause = "pinchos del foso"
	if cause != "":
		deaths += 1
		last_death = "%s (x=%d)" % [cause, int(x)]
		phase = Phase.DYING
		timer = 0.0
		vx = 0.0
		vy = 480.0
		grounded = false
		return

	if x + ORC_W >= FINISH_X:
		x = FINISH_X - ORC_W
		vx = 0.0
		phase = Phase.FINISHED


func _step_dying(dt: float) -> void:
	timer += dt
	vy += gravity * dt
	var floor_y: float = _ground_at(x + ORC_W * 0.5)
	y = maxf(y + vy * dt, floor_y - ORC_H * 0.8)
	if timer >= DEATH_DURATION:
		_respawn(Phase.COUNTDOWN)


func _ground_at(world_x: float) -> float:
	for seg: Array in TERRAIN:
		if world_x >= seg[0] and world_x < seg[1]:
			var span: float = seg[1] - seg[0]
			var t: float = clampf((world_x - seg[0]) / span, 0.0, 1.0)
			return lerpf(seg[2], seg[3], t)
	return TERRAIN[0][2] if world_x < TERRAIN[0][0] else TERRAIN[-1][3]


func _step_wall_hit(nx: float, ny: float) -> bool:
	var front: float = nx + ORC_W - 6.0
	var back: float = nx + 6.0
	var min_h: float = minf(y, ny)
	for i: int in range(TERRAIN.size() - 1):
		var left: Array = TERRAIN[i]
		var right: Array = TERRAIN[i + 1]
		if right[2] - left[3] <= 10.0:
			continue
		var step_x: float = right[0]
		if front > step_x and back < step_x + 14.0 and min_h < right[2] - 9.0:
			return true
	return false


func _hits_log() -> bool:
	var inset: float = 6.0
	return x + inset < LOG.position.x + LOG.size.x - inset * 0.5 \
		and x + ORC_W - inset > LOG.position.x + inset * 0.5 \
		and y + inset < LOG.position.y + LOG.size.y - inset * 0.5 \
		and y + ORC_H - inset > LOG.position.y


func _hits_spikes() -> bool:
	var spike_top: float = 0.0 - PIT_DEPTH + SPIKE_H
	var overlaps: bool = x + ORC_W - 8.0 > PIT_X + 4.0 and x + 8.0 < PIT_X + PIT_W - 4.0
	return overlaps and y <= spike_top


# ------------------------------------------------------------------ cámara y dibujo

static func to_view(p: Vector2) -> Vector2:
	return Vector2(p.x, -p.y)


func _update_camera(dt: float) -> void:
	var size: Vector2 = get_viewport_rect().size
	var zoom: float = maxf(size.y / 600.0, 0.34)
	_camera.zoom = Vector2(zoom, zoom)
	if phase == Phase.PLAYING:
		var target: float = _ground_at(x + ORC_W * 0.5) * 0.68
		cam_y += (target - cam_y) * clampf(dt * 6.0, 0.0, 1.0)
	# Orco al 17 % del ancho y suelo de cámara al 81 % del alto, como en Kotlin.
	_camera.position = Vector2(
		x + (0.5 - 0.17) * size.x / zoom,
		-cam_y - (0.81 - 0.5) * size.y / zoom
	)


func _process(_delta: float) -> void:
	queue_redraw()
	var phase_name: String = Phase.keys()[phase]
	var hint: String = ""
	match phase:
		Phase.READY:
			hint = "Toca la mitad derecha (o Espacio) para empezar"
		Phase.COUNTDOWN:
			hint = "Cuenta atrás: %d" % ceili(countdown_duration - timer)
		Phase.FINISHED:
			hint = "¡Meta! Toca para repetir"
	_label.text = "PROTOTIPO movimiento  |  %s  %s\nx=%d  y=%.1f  vy=%.0f  suelo=%s  saltos=%d/%d  tras_salto=%s\nmuertes=%d  última=%s  saltos totales=%d" % [
		phase_name, hint, int(x), y, vy, grounded, jumps_used, MAX_JUMPS,
		jumped_from_ground, deaths, last_death, jumps_total,
	]


func _draw() -> void:
	var ground_color: Color = Color(0.32, 0.42, 0.2)
	var deep: float = 600.0
	# Suelo, tramo a tramo.
	for seg: Array in TERRAIN:
		var poly: PackedVector2Array = PackedVector2Array([
			to_view(Vector2(seg[0], seg[2])),
			to_view(Vector2(seg[1], seg[3])),
			to_view(Vector2(seg[1], -deep)),
			to_view(Vector2(seg[0], -deep)),
		])
		draw_colored_polygon(poly, ground_color)
	# Foso con pinchos.
	var pit_top_left: Vector2 = to_view(Vector2(PIT_X, 0.0))
	draw_rect(Rect2(pit_top_left, Vector2(PIT_W, PIT_DEPTH)), Color(0.08, 0.06, 0.05))
	var spike_base_y: float = -PIT_DEPTH
	var n: int = 6
	for i: int in range(n):
		var sx: float = PIT_X + PIT_W * float(i) / n
		var w: float = PIT_W / n
		draw_colored_polygon(PackedVector2Array([
			to_view(Vector2(sx, spike_base_y)),
			to_view(Vector2(sx + w, spike_base_y)),
			to_view(Vector2(sx + w * 0.5, spike_base_y + SPIKE_H)),
		]), Color(0.75, 0.75, 0.78))
	# Tronco.
	draw_rect(Rect2(to_view(Vector2(LOG.position.x, LOG.position.y + LOG.size.y)), LOG.size), Color(0.45, 0.28, 0.14))
	# Meta.
	var finish_base: float = _ground_at(FINISH_X)
	draw_rect(Rect2(to_view(Vector2(FINISH_X, finish_base + 150.0)), Vector2(36.0, 150.0)), Color(0.95, 0.8, 0.2))
	# Orco (rectángulo 44x52).
	var orc_color: Color = Color(0.4, 0.75, 0.3) if phase != Phase.DYING else Color(0.85, 0.2, 0.2)
	draw_rect(Rect2(to_view(Vector2(x, y + ORC_H)), Vector2(ORC_W, ORC_H)), orc_color)
	# Mitad derecha: zona de salto (solo referencia visual).
	var view: Rect2 = get_viewport_rect()
	var top_left: Vector2 = _camera.get_screen_center_position() - view.size / (2.0 * _camera.zoom)
	var half_x: float = top_left.x + view.size.x / (2.0 * _camera.zoom.x)
	draw_line(Vector2(half_x, top_left.y), Vector2(half_x, top_left.y + view.size.y / _camera.zoom.y), Color(1, 1, 1, 0.15), 2.0)
