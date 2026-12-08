extends GutTest

var cat: GameCatalog


func before_all() -> void:
	cat = load(GameCatalog.CATALOG_PATH)


func test_worlds_in_order() -> void:
	assert_eq(cat.worlds.map(func(w: WorldData) -> StringName: return w.id), [&"tierras_toxicas", &"cuevas"])
	assert_eq(cat.worlds[0].display_name, "Tierras Tóxicas")
	assert_eq(cat.worlds[1].display_name, "Cuevas")
	assert_eq(cat.worlds[0].subtitle, "4 niveles • Ruinas ácidas, troncos, piedras y fosos")
	assert_eq(cat.worlds[1].subtitle, "3 niveles • Estalagmitas, terreno multinivel y techos letales")


func test_levels_metadata() -> void:
	# [mundo, número, short_label, total_length, finish]
	var rows: Array = [
		[0, 1, "Nivel 1 • Tutorial", 6800.0, Vector2(6400, 52)],
		[0, 2, "Nivel 2 • Estándar", 7920.0, Vector2(7700, 0)],
		[0, 3, "Nivel 3 • Extremo", 8400.0, Vector2(8180, 0)],
		[0, 4, "Nivel 4 • Colosos", 9000.0, Vector2(8780, 0)],
		[1, 1, "Nivel 1 • Galerías", 7920.0, Vector2(7700, 0)],
		[1, 2, "Nivel 2 • Abismo", 8600.0, Vector2(8380, 0)],
		[1, 3, "Nivel 3 • Sima Profunda", 8200.0, Vector2(7980, 0)],
	]
	assert_eq([cat.worlds[0].levels.size(), cat.worlds[1].levels.size()], [4, 3])
	for r: Array in rows:
		var lvl: LevelData = cat.worlds[r[0]].level(r[1])
		assert_eq([lvl.short_label, lvl.total_length, lvl.finish], [r[2], r[3], r[4]])
	assert_eq(cat.worlds[0].level(1).display_name, "Tierras Tóxicas • Nivel 1")
	assert_eq(cat.worlds[1].level(3).display_name, "Cuevas • Nivel 3")
	assert_eq(cat.worlds[0].level(4).subtitle, "Obstáculos gigantes (+50% altura) que exigen doble salto")


func test_skins() -> void:
	var expected := {
		&"verde_clasico": ["Verde Clásico", "4B6B32", "283B19", "6B8F47"],
		&"marron_tierra": ["Marrón Tierra", "6E4B33", "3E2718", "8C6347"],
		&"cobrizo": ["Cobrizo", "8F492C", "522514", "B0613E"],
		&"ceniza_oscura": ["Ceniza Oscura", "535E4B", "2D3428", "707D66"],
		&"acido_toxico": ["Ácido Tóxico", "5E8A2B", "324D14", "86B848"],
		&"carmesi": ["Carmesí", "7C3232", "4A1A1A", "A34B4B"],
	}
	assert_eq(cat.skins.size(), 6)
	for id: StringName in expected:
		var s: SkinData = cat.skin(id)
		var e: Array = expected[id]
		assert_eq([s.display_name, s.base, s.shadow, s.highlight], [e[0], Color(e[1]), Color(e[2]), Color(e[3])])


func test_models() -> void:
	var expected := {
		&"grimjaw": ["Grimjaw", "Señor de Guerra", &"verde_clasico", "8C1D18", "FFB300"],
		&"kragor": ["Kragor", "Corsario Tuerto", &"ceniza_oscura", "2B221D", "FF5252"],
		&"drekthar": ["Drek'thar", "Chamán Salvaje", &"marron_tierra", "5E35B1", "4DD0E1"],
		&"vorgath": ["Vorgath", "Coloso de Hierro", &"cobrizo", "37474F", "FF6E40"],
	}
	assert_eq(cat.models.size(), 4)
	for id: StringName in expected:
		var m: OrcModelData = cat.model(id)
		var e: Array = expected[id]
		assert_eq([m.display_name, m.role_title, m.default_skin.id, m.war_paint, m.eye],
			[e[0], e[1], e[2], Color(e[3]), Color(e[4])])
	assert_eq(cat.default_model.id, &"grimjaw")
	assert_eq(cat.models[0].description, "Hombrera de acero con pinchos y cicatriz de batalla")


func test_config_is_kotlin_config() -> void:
	assert_eq([cat.config.run_speed, cat.config.max_lives], [390.0, 5])
