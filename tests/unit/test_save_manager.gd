extends GutTest

const PATH := "user://tests/save.json"
var sm: Node


func before_each() -> void:
	DirAccess.make_dir_recursive_absolute("user://tests")
	sm = add_child_autofree(preload("res://scripts/autoload/save_manager.gd").new())
	sm.save_path = PATH


func after_each() -> void:
	for f: String in [PATH, PATH + ".tmp"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func test_missing_returns_empty() -> void:
	assert_eq(sm.load_data(), {})


func test_save_then_load() -> void:
	sm.save_data({"save_version": 1, "active_model": "kragor"})
	assert_eq(sm.load_data(), {"save_version": 1.0, "active_model": "kragor"})


func test_save_overwrites_previous() -> void:
	sm.save_data({"a": 1})
	sm.save_data({"a": 2})
	assert_eq(sm.load_data(), {"a": 2.0})


func test_corrupt_returns_empty() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{no es json")
	f.close()
	assert_eq(sm.load_data(), {})


func test_no_tmp_left_behind() -> void:
	sm.save_data({"a": 1})
	assert_false(FileAccess.file_exists(PATH + ".tmp"))
	assert_true(FileAccess.file_exists(PATH))
