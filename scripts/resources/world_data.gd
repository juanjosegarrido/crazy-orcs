class_name WorldData
extends Resource
## Mundo: conjunto ordenado de Niveles (CONTEXT.md).

@export var id: StringName
@export var display_name: String
@export var subtitle: String
@export var levels: Array[LevelData] = []


func level(number: int) -> LevelData:
	for l: LevelData in levels:
		if l.number == number:
			return l
	return null
