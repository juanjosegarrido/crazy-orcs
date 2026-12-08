extends GutTest
## Portados de GameProgressRepositoryTest.kt, con la Preselección nueva de docs/paridad.md.

const TT := &"tierras_toxicas"
const CV := &"cuevas"
const S := PlayerProgress.LevelState

var p: PlayerProgress


func before_each() -> void:
	p = PlayerProgress.new(load(GameCatalog.CATALOG_PATH))


func test_initial_unlocks_only_level_1_and_preselects_it() -> void:
	assert_eq([p.level_state(TT, 1), p.level_state(TT, 2), p.level_state(TT, 4)], [S.AVAILABLE, S.LOCKED, S.LOCKED])
	assert_eq([p.level_state(CV, 1), p.level_state(CV, 2)], [S.AVAILABLE, S.LOCKED])
	assert_eq([p.preselected_level(TT), p.preselected_level(CV)], [1, 1])


func test_completing_unlocks_sequentially_and_preselects_next() -> void:
	assert_true(p.mark_completed(TT, 1))
	assert_eq(p.level_state(TT, 1), S.COMPLETED)
	assert_eq(p.level_state(TT, 2), S.AVAILABLE)
	assert_eq(p.level_state(TT, 3), S.LOCKED)
	assert_eq(p.preselected_level(TT), 2)  # Kotlin decía 1: decisión de la paridad
	assert_eq(p.level_state(CV, 2), S.LOCKED)
	p.mark_completed(TT, 2)
	assert_eq(p.preselected_level(TT), 3)
	p.mark_completed(CV, 2)
	assert_eq(p.level_state(CV, 3), S.AVAILABLE)


func test_preselects_last_when_world_complete() -> void:
	for n in range(1, 5):
		p.mark_completed(TT, n)
	assert_eq(p.preselected_level(TT), 4)


func test_mark_completed_again_changes_nothing() -> void:
	p.mark_completed(TT, 3)
	assert_false(p.mark_completed(TT, 1))
	assert_eq(p.highest_completed(TT), 3)


func test_mark_completed_clamps() -> void:
	p.mark_completed(CV, 99)
	assert_eq(p.highest_completed(CV), 3)


func test_skins_are_per_model_and_follow_active() -> void:
	p.select_model(&"kragor")
	p.set_active_skin(&"carmesi")
	p.select_model(&"grimjaw")
	p.set_active_skin(&"cobrizo")
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"cobrizo"])
	p.select_model(&"kragor")
	assert_eq(p.skin_for(&"kragor").id, &"carmesi")
	assert_eq(p.skin_for(&"vorgath").id, &"cobrizo")  # su Piel por defecto


func test_default_is_grimjaw_with_verde_clasico() -> void:
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"verde_clasico"])


func test_unknown_ids_are_ignored() -> void:
	p.select_model(&"nadie")
	p.set_active_skin(&"morado")
	assert_eq([p.active_model().id, p.skin_for(&"grimjaw").id], [&"grimjaw", &"verde_clasico"])
