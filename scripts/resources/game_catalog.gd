class_name GameCatalog
extends Resource
## Única entrada a los datos del juego (ADR 0005).

const CATALOG_PATH := "res://data/catalogo.tres"

@export var worlds: Array[WorldData] = []
@export var models: Array[OrcModelData] = []
@export var skins: Array[SkinData] = []
@export var default_model: OrcModelData
@export var config: GameConfig


func world(id: StringName) -> WorldData:
	for w: WorldData in worlds:
		if w.id == id:
			return w
	return null


func model(id: StringName) -> OrcModelData:
	for m: OrcModelData in models:
		if m.id == id:
			return m
	return null


func skin(id: StringName) -> SkinData:
	for s: SkinData in skins:
		if s.id == id:
			return s
	return null
