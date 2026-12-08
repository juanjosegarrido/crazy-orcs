extends GutTest


func test_visible_range() -> void:
	assert_eq(LevelView.visible_range(Rect2(1000, -600, 1067, 600)), Vector2(800, 2267))


func test_visible_range_custom_margin() -> void:
	assert_eq(LevelView.visible_range(Rect2(0, 0, 100, 10), 0.0), Vector2(0, 100))
