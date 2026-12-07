package com.example.holamundogame.data

import com.example.holamundogame.game.model.BiomeId
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.OrcSkinColor
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class GameProgressRepositoryTest {
  @Test
  fun initialProgress_unlocksOnlyLevel1_andPreselectsLevel1() {
    val repo = GameProgressRepository(InMemoryProgressStorage())

    assertTrue(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_1))
    assertFalse(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_2))
    assertFalse(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_3))
    assertFalse(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_4))

    assertTrue(repo.isLevelUnlocked(LevelId.CAVE_LEVEL_1))
    assertFalse(repo.isLevelUnlocked(LevelId.CAVE_LEVEL_2))
    assertFalse(repo.isLevelUnlocked(LevelId.CAVE_LEVEL_3))

    assertEquals(LevelId.TOXIC_LEVEL_1, repo.getDefaultSelectedLevel(BiomeId.TOXIC_LANDS))
    assertEquals(LevelId.CAVE_LEVEL_1, repo.getDefaultSelectedLevel(BiomeId.CAVES))
  }

  @Test
  fun completingLevels_unlocksNextSequentially_andUpdatesSmartPreselection() {
    val storage = InMemoryProgressStorage()
    val repo = GameProgressRepository(storage)

    repo.markLevelCompleted(LevelId.TOXIC_LEVEL_1)
    assertTrue(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_2))
    assertFalse(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_3))
    assertEquals(LevelId.TOXIC_LEVEL_1, repo.getDefaultSelectedLevel(BiomeId.TOXIC_LANDS))

    // Completar Tierras Tóxicas no desbloquea niveles de Cuevas
    assertFalse(repo.isLevelUnlocked(LevelId.CAVE_LEVEL_2))

    repo.markLevelCompleted(LevelId.TOXIC_LEVEL_2)
    assertTrue(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_3))
    assertFalse(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_4))
    assertEquals(LevelId.TOXIC_LEVEL_2, repo.getDefaultSelectedLevel(BiomeId.TOXIC_LANDS))

    repo.markLevelCompleted(LevelId.TOXIC_LEVEL_3)
    assertTrue(repo.isLevelUnlocked(LevelId.TOXIC_LEVEL_4))
    assertEquals(LevelId.TOXIC_LEVEL_3, repo.getDefaultSelectedLevel(BiomeId.TOXIC_LANDS))

    repo.markLevelCompleted(LevelId.CAVE_LEVEL_2)
    assertTrue(repo.isLevelUnlocked(LevelId.CAVE_LEVEL_3))

    // Verificar persistencia al recrear el repositorio con el mismo storage
    val reloadedRepo = GameProgressRepository(storage)
    assertTrue(reloadedRepo.isLevelUnlocked(LevelId.TOXIC_LEVEL_4))
    assertTrue(reloadedRepo.isLevelUnlocked(LevelId.CAVE_LEVEL_3))
    assertEquals(LevelId.TOXIC_LEVEL_3, reloadedRepo.getDefaultSelectedLevel(BiomeId.TOXIC_LANDS))
  }

  @Test
  fun skinCustomization_persistsIndependentlyPerOrcModel() {
    val storage = InMemoryProgressStorage()
    val repo = GameProgressRepository(storage)

    repo.setSkinColorForModel(OrcModel.CORSAIR, OrcSkinColor.BLOOD_WAR)
    repo.setSkinColorForModel(OrcModel.WARLORD, OrcSkinColor.COPPER)

    val reloaded = GameProgressRepository(storage)
    assertEquals(OrcModel.WARLORD, reloaded.state.value.selectedAvatar.model)
    assertEquals(OrcSkinColor.COPPER, reloaded.state.value.selectedAvatar.skinColor)

    reloaded.selectModel(OrcModel.CORSAIR)
    assertEquals(OrcModel.CORSAIR, reloaded.state.value.selectedAvatar.model)
    assertEquals(OrcSkinColor.BLOOD_WAR, reloaded.state.value.selectedAvatar.skinColor)
  }
}
