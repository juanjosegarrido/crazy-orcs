class_name UiTestEnv
extends RefCounted
## Ayudante de test para pantallas: guardado aislado en user://tests/ y rutas falsas en el router.

const STUB := "res://tests/helpers/stub_screen.tscn"
var _saved_path: String
var _saved_routes: Dictionary


func enter() -> void:
	_saved_path = SaveManager.save_path
	SaveManager.save_path = "user://tests/ui.json"
	DirAccess.make_dir_recursive_absolute("user://tests")
	if FileAccess.file_exists(SaveManager.save_path):
		DirAccess.remove_absolute(SaveManager.save_path)
	GameState.reload()
	_saved_routes = SceneRouter.routes
	SceneRouter.routes = {&"main_menu": STUB, &"avatar_selection": STUB, &"level_selector": STUB, &"game": STUB}
	SceneRouter.clear()


func exit() -> void:
	SceneRouter.clear()
	SceneRouter.routes = _saved_routes
	SaveManager.save_path = _saved_path
	GameState.reload()


## Todos los textos visibles de Label y Button bajo `root`, para buscar en los tests.
static func texts(root: Node) -> Array[String]:
	var out: Array[String] = []
	for n: Node in root.find_children("*", "", true, false):
		if n is Label or n is Button:
			out.append(n.text)
	return out


static func button(root: Node, text: String) -> Button:
	for n: Node in root.find_children("*", "Button", true, false):
		if (n as Button).text == text:
			return n
	return null
