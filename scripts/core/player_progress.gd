class_name PlayerProgress
extends RefCounted
## Progreso del jugador: Guerrero activo, Piel de cada Modelo y Nivel más alto Superado
## por Mundo (CONTEXT.md, reglas 7-10). Sin nodos ni disco: el formato es de SaveCodec.

enum LevelState { LOCKED, AVAILABLE, COMPLETED }

var catalog: GameCatalog

var _active: StringName
var _skins: Dictionary = {}    # StringName (modelo) -> StringName (piel)
var _highest: Dictionary = {}  # StringName (mundo) -> int


func _init(cat: GameCatalog) -> void:
	catalog = cat
	_active = cat.default_model.id
	for m: OrcModelData in cat.models:
		_skins[m.id] = m.default_skin.id
	for w: WorldData in cat.worlds:
		_highest[w.id] = 0


func level_state(world_id: StringName, number: int) -> LevelState:
	var highest := highest_completed(world_id)
	if number <= highest:
		return LevelState.COMPLETED
	if number == highest + 1:
		return LevelState.AVAILABLE
	return LevelState.LOCKED


func highest_completed(world_id: StringName) -> int:
	return _highest.get(world_id, 0)


func preselected_level(world_id: StringName) -> int:
	return clampi(highest_completed(world_id) + 1, 1, _level_count(world_id))


func mark_completed(world_id: StringName, number: int) -> bool:
	if not _highest.has(world_id):
		return false
	var clamped := clampi(number, 0, _level_count(world_id))
	if clamped <= highest_completed(world_id):
		return false
	_highest[world_id] = clamped
	return true


func select_model(model_id: StringName) -> void:
	if catalog.model(model_id) != null:
		_active = model_id


func set_active_skin(skin_id: StringName) -> void:
	if catalog.skin(skin_id) != null:
		_skins[_active] = skin_id


func active_model() -> OrcModelData:
	return catalog.model(_active)


func skin_for(model_id: StringName) -> SkinData:
	return catalog.skin(_skins.get(model_id, &""))


func _level_count(world_id: StringName) -> int:
	var w := catalog.world(world_id)
	return w.levels.size() if w != null else 0
