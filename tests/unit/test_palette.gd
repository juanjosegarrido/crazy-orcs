extends GutTest


func test_palette_matches_kotlin() -> void:
	assert_eq(Palette.TOXIC_SKY_TOP, Color("09070F"))
	assert_eq(Palette.PIT_VOID, Color("050507"))
	assert_eq(Palette.ORC_TUSK, Color("DCD3B8"))
	assert_eq(Palette.PANEL_DARK, Color("121016EB"))  # ARGB de Kotlin → RGBA
	assert_eq(Palette.GOLD_BRIGHT, Color("EBD07A"))
	assert_eq(Palette.CAVE_CRYSTAL_GLOW, Color("468C98"))


func test_orc_colors() -> void:
	var cat: GameCatalog = load(GameCatalog.CATALOG_PATH)
	var c := OrcPainter.colors(cat.model(&"kragor"), cat.skin(&"carmesi"))
	assert_eq([c.skin, c.shadow, c.highlight], [Color("7C3232"), Color("4A1A1A"), Color("A34B4B")])
	assert_eq([c.war_paint, c.eye], [Color("2B221D"), Color("FF5252")])
	assert_eq([c.outline, c.leather, c.iron, c.tusk, c.sclera],
		[Palette.ORC_OUTLINE, Palette.ORC_LEATHER, Palette.ORC_IRON, Palette.ORC_TUSK, Palette.ORC_EYE_SCLERA])
