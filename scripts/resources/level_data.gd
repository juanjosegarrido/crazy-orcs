class_name LevelData
extends Resource
## Nivel de un Mundo. Coordenadas de mundo, Y hacia arriba (ADR 0003).

@export var number: int
@export var short_label: String
@export var display_name: String
@export var subtitle: String
@export var total_length: float
## Posición de la Meta: x y altura de su base.
@export var finish: Vector2
@export var terrain: Array[TerrainSegmentData] = []
@export var obstacles: Array[ObstacleData] = []
@export var pits: Array[PitData] = []
@export var ceilings: Array[CeilingData] = []
@export var tutorial: Array[TutorialTriggerData] = []
