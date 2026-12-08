extends Node
## Progreso vivo entre pantallas (ADR 0006): carga el catálogo y el guardado, aplica las
## acciones del jugador, guarda tras cada cambio y avisa con progress_changed.

signal progress_changed

var catalog: GameCatalog
var progress: PlayerProgress


func _ready() -> void:
	catalog = load(GameCatalog.CATALOG_PATH)
	reload()


func reload() -> void:
	if catalog == null:
		catalog = load(GameCatalog.CATALOG_PATH)
	progress = SaveCodec.decode(SaveManager.load_data(), catalog)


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
