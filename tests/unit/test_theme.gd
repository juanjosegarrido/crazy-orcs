extends GutTest

var theme: Theme


func before_all() -> void:
	theme = load("res://ui/theme.tres")


func test_theme_is_project_theme() -> void:
	assert_eq(ProjectSettings.get_setting("gui/theme/custom"), "res://ui/theme.tres")


func test_variations_used_by_scenes_exist() -> void:
	var expected := {
		&"ScreenBackground": &"Panel", &"SplashBackground": &"Panel", &"Dimmer": &"Panel",
		&"ScreenMargin": &"MarginContainer",
		&"PanelDark": &"PanelContainer", &"OverlayPanel": &"PanelContainer",
		&"ActionButton": &"Button", &"StartButton": &"Button", &"OutlineButton": &"Button",
		&"ChoiceButton": &"Button", &"WorldCard": &"Button", &"LevelRow": &"Button",
		&"TitleLabel": &"Label", &"DangerTitleLabel": &"Label", &"SectionLabel": &"Label",
		&"CardTitle": &"Label", &"MutedLabel": &"Label", &"ProgressLabel": &"Label", &"BadgeLabel": &"Label",
		&"StatusLabel": &"Label", &"HudLabel": &"Label", &"AccentLabel": &"Label", &"CountdownLabel": &"Label",
		&"LoadingBar": &"ProgressBar", &"AdvanceBar": &"ProgressBar", &"TightColumn": &"VBoxContainer",
	}
	for variation: StringName in expected:
		assert_eq(theme.get_type_variation_base(variation), expected[variation], str(variation))


func test_panel_dark_colors() -> void:
	var sb: StyleBoxFlat = theme.get_stylebox("panel", &"PanelDark")
	assert_eq([sb.bg_color, sb.border_color], [Palette.PANEL_DARK, Palette.GOLD_TRIM])
	assert_gt(sb.border_width_left, 0)


func test_action_button_colors() -> void:
	var sb: StyleBoxFlat = theme.get_stylebox("normal", &"ActionButton")
	assert_eq([sb.bg_color, sb.border_color], [Palette.TOXIC_ACTION, Palette.GOLD_BRIGHT])
	assert_eq(theme.get_color("font_color", &"ActionButton"), Palette.PARCHMENT_TEXT)


func test_text_colors() -> void:
	assert_eq(theme.get_color("font_color", &"Label"), Palette.PARCHMENT_TEXT)
	assert_eq(theme.get_color("font_color", &"TitleLabel"), Palette.GOLD_BRIGHT)
	assert_eq(theme.get_color("font_color", &"MutedLabel"), Palette.MUTED_TEXT)
	assert_eq(theme.get_color("font_color", &"DangerTitleLabel"), Palette.CRIMSON_DANGER)


func test_bars_fill_colors() -> void:
	assert_eq((theme.get_stylebox("fill", &"LoadingBar") as StyleBoxFlat).bg_color, Palette.GOLD_BRIGHT)
	assert_eq((theme.get_stylebox("fill", &"AdvanceBar") as StyleBoxFlat).bg_color, Palette.TOXIC_CRUST_HIGHLIGHT)
