extends GutTest
## Smoke tests: cada painter dibuja sin errores. El aspecto se comprueba con capturas.

var cat: GameCatalog


func before_all() -> void:
	cat = load(GameCatalog.CATALOG_PATH)


func _probe(paint: Callable) -> DrawProbe:
	var p: DrawProbe = add_child_autofree(DrawProbe.new())
	p.paint = paint
	p.queue_redraw()
	return p


func test_backdrop_draws_both_worlds() -> void:
	for id: StringName in [&"tierras_toxicas", &"cuevas"]:
		var p := _probe(func(c: CanvasItem) -> void:
			BackdropPainter.draw(c, id, Vector2(1280, 720), 2500.0, 583.0))
		await wait_process_frames(2)
		assert_true(p.drawn, str(id))


func test_terrain_draws_all_levels() -> void:
	for w: WorldData in cat.worlds:
		for l: LevelData in w.levels:
			var p := _probe(func(c: CanvasItem) -> void:
				TerrainPainter.draw(c, l, -200.0, l.total_length + 400.0, w.id))
			await wait_process_frames(2)
			assert_true(p.drawn, l.display_name)
