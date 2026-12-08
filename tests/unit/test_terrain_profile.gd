extends GutTest

var t: TerrainProfile


func before_each() -> void:
	t = TerrainProfile.new([LevelFactory.seg(0, 300, 0, 0), LevelFactory.seg(300, 700, 0, 80),
		LevelFactory.seg(700, 1500, 80, 80), LevelFactory.seg(1500, 2200, 130, 130),
		LevelFactory.seg(2200, 3000, 138, 138)])


func test_ground_flat_and_slope() -> void:
	assert_almost_eq(t.ground_height_at(100), 0.0, 0.001)
	assert_almost_eq(t.ground_height_at(500), 40.0, 0.001)


func test_ground_outside_segments() -> void:
	assert_eq([t.ground_height_at(-50), t.ground_height_at(9999), TerrainProfile.new([]).ground_height_at(5)],
		[0.0, 138.0, 0.0])


func test_is_slope_threshold() -> void:
	assert_eq([TerrainProfile.is_slope(LevelFactory.seg(0, 1, 0, 0.5)), TerrainProfile.is_slope(LevelFactory.seg(0, 1, 0, 0.6))],
		[false, true])


func test_step_wall_above_10_hits() -> void:
	assert_true(t.step_wall_hit(80.0, 1500.0 - 44.0 + 7.0, 80.0, 44.0))  # escalón de +50 en x = 1500


func test_step_of_10_or_less_does_not_hit() -> void:
	assert_false(t.step_wall_hit(130.0, 2200.0 - 44.0 + 7.0, 130.0, 44.0))  # +8


func test_no_hit_if_above_step_top_minus_9() -> void:
	assert_false(t.step_wall_hit(122.0, 1500.0 - 44.0 + 7.0, 125.0, 44.0))


func test_no_hit_far_from_step() -> void:
	assert_false(t.step_wall_hit(80.0, 1000.0, 80.0, 44.0))
