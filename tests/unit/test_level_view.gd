extends GutTest


func test_visible_range() -> void:
	assert_eq(LevelView.visible_range(Rect2(1000, -600, 1067, 600)), Vector2(800, 2267))


func test_visible_range_custom_margin() -> void:
	assert_eq(LevelView.visible_range(Rect2(0, 0, 100, 10), 0.0), Vector2(0, 100))


func test_first_segment_extends_to_view_left() -> void:  # como Kotlin: el suelo llega al borde de la pantalla
	var s := LevelFactory.seg(0, 5200, 0, 0)
	assert_eq(TerrainPainter.segment_left(0, s, -300.0), -300.0)
	assert_eq(TerrainPainter.segment_left(1, s, -300.0), 0.0)
	assert_eq(TerrainPainter.segment_left(0, s, -INF), -2000.0)
