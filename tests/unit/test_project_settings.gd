extends GutTest
## Ajustes del proyecto que fija la paridad (docs/paridad.md) o la arquitectura.


func test_orientation_is_sensor_landscape() -> void:  # Kotlin: SCREEN_ORIENTATION_SENSOR_LANDSCAPE
	assert_eq(ProjectSettings.get_setting("display/window/handheld/orientation"), DisplayServer.SCREEN_SENSOR_LANDSCAPE)


func test_physics_at_60_hz() -> void:
	assert_eq(ProjectSettings.get_setting("physics/common/physics_ticks_per_second"), 60)


func test_back_does_not_quit_by_itself() -> void:  # lo gestiona SceneRouter (ADR 0006)
	assert_false(ProjectSettings.get_setting("application/config/quit_on_go_back"))


func test_main_scene_is_splash() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/ui/splash.tscn")


func test_project_icon_is_vector_render_512() -> void:
	var path: String = ProjectSettings.get_setting("application/config/icon")
	assert_eq(path, "res://assets/icon/icon_512.png")
	var img := (load(path) as Texture2D).get_image()
	assert_eq(img.get_size(), Vector2i(512, 512))  # el mismo archivo sirve para la ficha de Google Play


func test_android_presets_use_adaptive_layers() -> void:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load("res://export_presets.cfg"), OK)
	for section: String in ["preset.0.options", "preset.1.options"]:
		assert_eq(cfg.get_value(section, "launcher_icons/main_192x192", ""), "res://assets/icon/icon_512.png", section)
		assert_eq(cfg.get_value(section, "launcher_icons/adaptive_foreground_432x432", ""), "res://assets/icon/adaptive_foreground_432.png", section)
		assert_eq(cfg.get_value(section, "launcher_icons/adaptive_background_432x432", ""), "res://assets/icon/adaptive_background_432.png", section)
		assert_eq(cfg.get_value(section, "launcher_icons/adaptive_monochrome_432x432", ""), "res://assets/icon/adaptive_foreground_432.png", section)
