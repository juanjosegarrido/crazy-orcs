extends GutTest

const STUB := "res://tests/helpers/stub_screen.tscn"
var saved_routes: Dictionary
var saved_quit: Callable
var quits := 0


func before_each() -> void:
	saved_routes = SceneRouter.routes
	saved_quit = SceneRouter.quit_callable
	SceneRouter.routes = {&"a": STUB, &"b": STUB, &"c": STUB}
	quits = 0
	SceneRouter.quit_callable = func() -> void: quits += 1
	SceneRouter.clear()
	watch_signals(SceneRouter)


func after_each() -> void:
	SceneRouter.clear()
	SceneRouter.routes = saved_routes
	SceneRouter.quit_callable = saved_quit


func test_go_to_back_replace_reset_to() -> void:
	SceneRouter.go_to(&"a")
	var first := SceneRouter.current()
	SceneRouter.go_to(&"b")
	assert_eq(SceneRouter.depth(), 2)
	assert_false(first.is_inside_tree())  # la anterior se saca del árbol, sin liberarse
	SceneRouter.back()
	assert_eq([SceneRouter.current(), SceneRouter.depth()], [first, 1])
	assert_true(first.is_inside_tree())
	SceneRouter.replace(&"b")
	assert_eq(SceneRouter.depth(), 1)
	assert_ne(SceneRouter.current(), first)
	SceneRouter.go_to(&"c")
	SceneRouter.reset_to(&"a")
	assert_eq(SceneRouter.depth(), 1)


func test_setup_before_ready_with_params() -> void:
	SceneRouter.go_to(&"a", {"world_id": &"cuevas"})
	var s := SceneRouter.current()
	assert_eq(s.events, ["setup", "ready"])
	assert_eq(s.params, {"world_id": &"cuevas"})


func test_back_asks_screen_first() -> void:
	SceneRouter.go_to(&"a")
	SceneRouter.go_to(&"b")
	SceneRouter.current().back_result = true
	SceneRouter.back()
	assert_eq(SceneRouter.depth(), 2)


func test_back_at_root_quits() -> void:
	SceneRouter.go_to(&"a")
	SceneRouter.back()
	assert_eq([quits, SceneRouter.depth()], [1, 1])


func test_quit_requested_once() -> void:
	SceneRouter.go_to(&"a")
	SceneRouter.back()
	SceneRouter.back()
	assert_eq(quits, 1)


func test_back_with_empty_stack_does_nothing() -> void:
	SceneRouter.back()  # durante el splash no hay pila
	assert_eq([quits, SceneRouter.depth()], [0, 0])


func test_go_back_notification_calls_back() -> void:
	SceneRouter.go_to(&"a")
	SceneRouter.go_to(&"b")
	SceneRouter._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(SceneRouter.depth(), 1)


func test_navigated_signal() -> void:
	SceneRouter.go_to(&"a", {"x": 1})
	assert_signal_emitted_with_parameters(SceneRouter, "navigated", [&"a", {"x": 1}])


func test_duplicate_go_back_in_same_frame_counts_once() -> void:
	# Android entrega NOTIFICATION_WM_GO_BACK_REQUEST dos veces por pulsación (visto en el emulador).
	SceneRouter.go_to(&"a")
	SceneRouter.go_to(&"b")
	SceneRouter._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	SceneRouter._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq([SceneRouter.depth(), quits], [1, 0])


func test_go_back_in_later_frame_counts_again() -> void:
	SceneRouter.go_to(&"a")
	SceneRouter.go_to(&"b")
	SceneRouter._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	await wait_process_frames(1)
	SceneRouter._notification(NOTIFICATION_WM_GO_BACK_REQUEST)
	assert_eq(quits, 1)
