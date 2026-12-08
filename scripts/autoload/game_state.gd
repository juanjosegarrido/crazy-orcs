extends Node
## Progreso vivo entre pantallas (ADR 0006): catálogo y guardado, acciones del jugador,
## guardado tras cada cambio y aviso con progress_changed.
## No carga nada al arrancar: el splash carga el catálogo en hilo y lo entrega con use_catalog().
## Si alguien lo pide antes (tests, escenas sueltas), se carga en ese momento.

signal progress_changed

var catalog: GameCatalog:
	get:
		if _catalog == null:
			_catalog = load(GameCatalog.CATALOG_PATH)
		return _catalog
var progress: PlayerProgress:
	get:
		if _progress == null:
			reload()
		return _progress

var _catalog: GameCatalog
var _progress: PlayerProgress


func use_catalog(cat: GameCatalog) -> void:
	_catalog = cat
	reload()


func reload() -> void:
	_progress = SaveCodec.decode(SaveManager.load_data(), catalog)


func select_model(id: StringName) -> void:
	progress.select_model(id)
	_changed()


func set_active_skin(id: StringName) -> void:
	progress.set_active_skin(id)
	_changed()


func complete_level(world_id: StringName, number: int) -> void:
	if progress.mark_completed(world_id, number):
		_changed()


func _changed() -> void:
	SaveManager.save_data(SaveCodec.encode(progress))
	progress_changed.emit()
