class_name SaveCodec
extends RefCounted
## Formato del guardado (ADR 0008). Nunca falla: lo inválido vuelve al valor por defecto.
## Si cambia el formato: sube SAVE_VERSION, añade la migración en _migrate() y un
## fixture de la versión anterior en tests/fixtures/saves/.

const SAVE_VERSION := 1


static func encode(p: PlayerProgress) -> Dictionary:
	var skins := {}
	for m: OrcModelData in p.catalog.models:
		skins[String(m.id)] = String(p.skin_for(m.id).id)
	var highest := {}
	for w: WorldData in p.catalog.worlds:
		highest[String(w.id)] = p.highest_completed(w.id)
	return {
		"save_version": SAVE_VERSION,
		"active_model": String(p.active_model().id),
		"skins": skins,
		"highest_completed": highest,
	}


static func decode(data: Variant, cat: GameCatalog) -> PlayerProgress:
	var p := PlayerProgress.new(cat)
	if not data is Dictionary:
		return p
	var migrated := _migrate(data)
	if migrated.is_empty():
		return p
	var skins: Variant = migrated.get("skins", {})
	if skins is Dictionary:
		for model_id: Variant in skins:
			if cat.model(StringName(str(model_id))) == null:
				continue  # un Modelo desconocido no debe pasar su Piel a otro
			p.select_model(StringName(str(model_id)))
			p.set_active_skin(StringName(str(skins[model_id])))
	var highest: Variant = migrated.get("highest_completed", {})
	if highest is Dictionary:
		for world_id: Variant in highest:
			var n: Variant = highest[world_id]
			if n is float or n is int:
				p.mark_completed(StringName(str(world_id)), int(n))
	p.select_model(cat.default_model.id)
	p.select_model(StringName(str(migrated.get("active_model", ""))))
	return p


## Lleva los datos a SAVE_VERSION. Devuelve {} si la versión no se puede leer.
static func _migrate(data: Dictionary) -> Dictionary:
	var version: Variant = data.get("save_version")
	if not (version is float or version is int):
		return {}
	match int(version):
		1:
			return data
		_:
			return {}
