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
