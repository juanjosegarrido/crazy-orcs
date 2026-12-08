extends GutTest
## ui/theme.tres es la única fuente visual (CLAUDE.md): ninguna escena sobrescribe estilos.


func _scenes(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".tscn"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		out.append_array(_scenes(dir.path_join(d)))
	return out


func test_no_theme_overrides_in_scenes() -> void:
	var scenes := _scenes("res://scenes")
	assert_gt(scenes.size(), 10)
	for path: String in scenes:
		assert_false(FileAccess.get_file_as_string(path).contains("theme_override_"), path)


func test_only_project_theme_exists() -> void:
	for path: String in _scenes("res://scenes"):
		assert_false(FileAccess.get_file_as_string(path).contains("type=\"Theme\""), path)
