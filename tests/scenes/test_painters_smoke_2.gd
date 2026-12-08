extends GutTest

var cat: GameCatalog


func before_all() -> void:
	cat = load(GameCatalog.CATALOG_PATH)


func _probe(paint: Callable) -> DrawProbe:
	var p: DrawProbe = add_child_autofree(DrawProbe.new())
	p.paint = paint
	p.queue_redraw()
	return p


func test_draws_each_obstacle_visual() -> void:
	for v: ObstacleData.Visual in ObstacleData.Visual.values():
		var o := LevelFactory.obstacle(100, 50, 80, 0.0, v)
		var p := _probe(func(c: CanvasItem) -> void: ObstaclePainter.draw(c, o))
		await wait_process_frames(2)
		assert_true(p.drawn, str(v))


func test_draws_ceilings() -> void:
	var l := cat.world(&"cuevas").level(3)
	var p := _probe(func(c: CanvasItem) -> void: CeilingPainter.draw(c, l.ceilings, 0.0, 9000.0))
	await wait_process_frames(2)
	assert_true(p.drawn)


func test_draws_finish() -> void:
	var p := _probe(func(c: CanvasItem) -> void: FinishPainter.draw(c, Vector2(6400, 52), cat.config))
	await wait_process_frames(2)
	assert_true(p.drawn)


func test_draws_each_model_and_head() -> void:
	for m: OrcModelData in cat.models:
		for pose_kind: OrcPose.Kind in OrcPose.Kind.values():
			var pose := OrcPose.new()
			pose.kind = pose_kind
			pose.death_progress = 0.5
			var p := _probe(func(c: CanvasItem) -> void:
				OrcPainter.draw(c, m, m.default_skin, pose, Rect2(0, 0, 44, 52))
				OrcPainter.draw_head(c, m, m.default_skin, Rect2(0, 0, 24, 24)))
			await wait_process_frames(2)
			assert_true(p.drawn, "%s %d" % [m.id, pose_kind])
