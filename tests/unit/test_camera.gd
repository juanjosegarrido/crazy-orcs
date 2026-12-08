extends GutTest


func _screen(world_view: Vector2, center: Vector2, vp: Vector2) -> Vector2:
	return (world_view - center) * CameraRig.zoom_for(vp) + vp / 2.0


func test_to_view_inverts_y() -> void:
	assert_eq(WorldSpace.to_view(Vector2(10, 52)), Vector2(10, -52))
	assert_eq(WorldSpace.rect_to_view(100, 0, 50, 68), Rect2(100, -68, 50, 68))


func test_zoom() -> void:
	assert_eq([CameraRig.zoom_for(Vector2(1280, 720)), CameraRig.zoom_for(Vector2(1280, 150))], [1.2, 0.34])


func test_center_reproduces_kotlin_framing() -> void:
	var vp := Vector2(1280, 720)
	var c := CameraRig.center_for(1000.0, 0.0, vp)
	assert_almost_eq(_screen(Vector2(1000, 0), c, vp), Vector2(0.17 * 1280, 0.81 * 720), Vector2(0.01, 0.01))


func test_center_keeps_framing_on_wide_screens() -> void:
	for vp: Vector2 in [Vector2(1560, 720), Vector2(1280, 960)]:
		var c := CameraRig.center_for(3000.0, 34.0, vp)
		assert_almost_eq(_screen(Vector2(3000, -34), c, vp), Vector2(0.17 * vp.x, 0.81 * vp.y), Vector2(0.01, 0.01))


func test_follow_smoothing() -> void:
	var cam: CameraRig = add_child_autofree(CameraRig.new())
	cam.follow(0.0, 100.0, 1.0 / 60.0)
	assert_almost_eq(cam.cam_y, 6.8, 0.001)


func test_snap() -> void:
	var cam: CameraRig = add_child_autofree(CameraRig.new())
	cam.snap(0.0, 100.0)
	assert_almost_eq(cam.cam_y, 68.0, 0.001)
