extends GutTest

const DT := 1.0 / 60.0
var cfg := GameConfig.new()
var flat := TerrainProfile.new([])
var no_pits: Array[PitData] = []


func _running() -> OrcState:
	var o := OrcState.new()
	o.vx = 390.0
	return o


func test_ground_jump_then_double_then_none() -> void:
	var o := _running()
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.JUMP)
	assert_eq(o.vy, 960.0)
	OrcPhysics.integrate(o, DT, cfg, flat, no_pits)
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.DOUBLE)
	assert_eq(o.vy, 880.0)
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.NONE)


func test_landing_resets_jumps() -> void:
	var o := _running()
	OrcPhysics.try_jump(o, cfg)
	for i in 120:
		OrcPhysics.integrate(o, DT, cfg, flat, no_pits)
	assert_eq([o.grounded, o.jumps_used, o.jumped_from_ground, o.y], [true, 0, false, 0.0])


func test_follows_slopes_without_jumping() -> void:
	var t := TerrainProfile.new([LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80), LevelFactory.seg(700, 1100, 80, 30)])
	var o := _running()
	var max_y := 0.0
	while o.x < 1050.0:
		OrcPhysics.integrate(o, DT, cfg, t, no_pits)
		max_y = maxf(max_y, o.y)
	assert_gte(max_y, 75.0)
	assert_true(o.grounded)


func test_no_air_jump_after_walking_off_edge() -> void:
	var t := TerrainProfile.new([LevelFactory.seg(0, 100, 120, 120), LevelFactory.seg(100, 2000, 0, 0)])
	var o := _running()
	o.y = 120.0
	while o.grounded:
		OrcPhysics.integrate(o, DT, cfg, t, no_pits)
	assert_eq(OrcPhysics.try_jump(o, cfg), OrcPhysics.Jump.NONE)  # regla nueva de la paridad


func test_falls_over_pit() -> void:
	var o := _running()
	var pits: Array[PitData] = [LevelFactory.pit(30, 92)]
	for i in 10:
		OrcPhysics.integrate(o, 0.025, cfg, flat, pits)
	assert_lt(o.y, 0.0)


func test_step_wall_reported() -> void:
	var t := TerrainProfile.new([LevelFactory.seg(0, 100, 0, 0), LevelFactory.seg(100, 500, 60, 60)])
	var o := _running()
	var hit := false
	for i in 30:
		hit = hit or OrcPhysics.integrate(o, DT, cfg, t, no_pits)
	assert_true(hit)


func test_anim_time_advances() -> void:
	var o := _running()
	OrcPhysics.integrate(o, 0.1, cfg, flat, no_pits)
	assert_almost_eq(o.anim_time, 0.1, 0.0001)
