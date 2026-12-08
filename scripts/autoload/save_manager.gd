extends Node
## Lee y escribe el guardado en disco (ADR 0006). No conoce el formato: eso es de SaveCodec.
## Escribe en un temporal y lo renombra, para que un cierre a mitad no corrompa el guardado.

var save_path: String = "user://save.json"


func load_data() -> Variant:
	if not FileAccess.file_exists(save_path):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK:
		return {}
	var parsed: Variant = json.data
	return parsed if parsed is Dictionary else {}


func save_data(data: Dictionary) -> void:
	var tmp := save_path + ".tmp"
	DirAccess.make_dir_recursive_absolute(save_path.get_base_dir())
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: no se puede escribir %s" % tmp)
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var err := DirAccess.rename_absolute(tmp, save_path)
	if err != OK:
		push_error("SaveManager: no se puede renombrar %s (%d)" % [tmp, err])
