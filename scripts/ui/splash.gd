extends Control
## Splash (docs/paridad.md): logo y barra que refleja la carga real del catálogo, mínimo 1 s.
## Al terminar navega al menú principal y se libera (no entra en la pila del router).

@export var min_seconds := 1.0

var _elapsed := 0.0
var _done := false

@onready var _bar: ProgressBar = %LoadingBar


func _ready() -> void:
	ResourceLoader.load_threaded_request(GameCatalog.CATALOG_PATH)


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed += delta
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(GameCatalog.CATALOG_PATH, progress)
	var loaded := status == ResourceLoader.THREAD_LOAD_LOADED or status == ResourceLoader.THREAD_LOAD_FAILED \
		or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE
	_bar.value = 100.0 if loaded else float(progress[0]) * 100.0 if not progress.is_empty() else 0.0
	if loaded and _elapsed >= min_seconds:
		_done = true
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			ResourceLoader.load_threaded_get(GameCatalog.CATALOG_PATH)
		SceneRouter.reset_to(&"main_menu")
		queue_free()
