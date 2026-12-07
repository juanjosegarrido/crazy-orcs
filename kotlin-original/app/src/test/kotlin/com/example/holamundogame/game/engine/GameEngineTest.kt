package com.example.holamundogame.game.engine

import com.example.holamundogame.game.model.CeilingZone
import com.example.holamundogame.game.model.FinishLine
import com.example.holamundogame.game.model.GameConfig
import com.example.holamundogame.game.model.GamePhase
import com.example.holamundogame.game.model.LevelDefinition
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.ObstacleEntity
import com.example.holamundogame.game.model.ObstacleVisual
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.OrcSkinColor
import com.example.holamundogame.game.model.SpikePitEntity
import com.example.holamundogame.game.model.TerrainSegment
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class GameEngineTest {
  private fun emptyLevel(levelId: LevelId, config: GameConfig): LevelDefinition {
    return LevelDefinition(
      id = levelId,
      totalLength = config.levelLength,
      finishLine = FinishLine(
        x = config.levelLength,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
    )
  }

  @Test
  fun allSevenLevels_haveExpectedStructureTutorialSpacingAndVisualVariety() {
    val config = GameConfig()
    assertEquals(7, LevelId.entries.size)

    // Tierras Tóxicas Nivel 1 (Tutorial: 4 triggers con antelación real >= 380u + escalón abrupto)
    val tut = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_1).currentState.level
    assertEquals(2, tut.entities.size)
    assertEquals(2, tut.spikePits.size)
    assertFalse(tut.spikePits[0].isLong)
    assertTrue(tut.spikePits[1].isLong)
    assertEquals(4, tut.tutorialTriggers.size)
    assertTrue(tut.entities[0].x - tut.tutorialTriggers[0].triggerX >= 380f)
    assertTrue(tut.spikePits[0].x - tut.tutorialTriggers[1].triggerX >= 380f)
    assertTrue(tut.spikePits[1].x - tut.tutorialTriggers[2].triggerX >= 380f)
    val abruptStepX = tut.terrainSegments[1].startX
    assertTrue(tut.terrainSegments[1].startY - tut.terrainSegments[0].endY > 10f)
    assertTrue(abruptStepX - tut.tutorialTriggers[3].triggerX >= 380f)

    // Tierras Tóxicas Nivel 2 vs Nivel 3 y Nivel 4 (troncos/piedras y saltos dobles obligatorios)
    val t2 = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_2).currentState.level
    val t3 = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_3).currentState.level
    val t4 = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_4).currentState.level
    assertTrue(tut.totalLength < t2.totalLength)
    assertTrue(t3.terrainSegments.any { it.isSlope })
    val t2Obstacles = t2.entities.filterIsInstance<ObstacleEntity>()
    assertTrue(t2Obstacles.any { it.visual == ObstacleVisual.CUT_LOG })
    assertTrue(t2Obstacles.any { it.visual == ObstacleVisual.MOSSY_STONE })
    val t4Obstacles = t4.entities.filterIsInstance<ObstacleEntity>()
    val normalMaxHeight = t2Obstacles.maxOf { it.height }
    val tallObstacles = t4Obstacles.filter { it.height >= normalMaxHeight * 1.5f }
    assertTrue("El Nivel 4 de Tierras Tóxicas debe tener obstáculos un 50%+ más altos", tallObstacles.size >= 3)

    // Cuevas Nivel 1, 2 y 3 (rocas cavernosas, estalagmitas, terreno multinivel y caídas bajo techo)
    val c1 = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_1).currentState.level
    val c2 = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_2).currentState.level
    val c3 = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_3).currentState.level
    assertTrue(c1.ceilingZones.isNotEmpty())
    assertTrue(c2.ceilingZones.minOf { it.ceilingY } < c1.ceilingZones.minOf { it.ceilingY })
    val c1Obstacles = c1.entities.filterIsInstance<ObstacleEntity>()
    assertTrue(c1Obstacles.any { it.visual == ObstacleVisual.STALAGMITE })
    assertTrue(c1Obstacles.any { it.visual == ObstacleVisual.CAVE_BOULDER })
    assertTrue(c3.terrainSegments.any { it.isSlope })
    assertTrue(
      c3.terrainSegments.zipWithNext().any { (left, right) -> left.endY - right.startY >= 100f },
    )
  }

  @Test
  fun tutorialTrigger_pausesEarlier_allowingReactionRunwayAfterResume() {
    val config = GameConfig()
    val engine = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_1)
    engine.start()

    var steps = 0
    while (engine.currentState.phase == GamePhase.PLAYING && steps < 200) {
      engine.update(1f / 60f)
      steps++
    }

    assertEquals(GamePhase.TUTORIAL_PAUSED, engine.currentState.phase)
    assertNotNull(engine.currentState.activeTutorial)

    val pausedX = engine.currentState.orc.x
    val pausedCamX = engine.currentState.camera.x
    val pausedElapsed = engine.currentState.elapsedSeconds
    val firstObstacleX = engine.currentState.level.entities.first().x

    // Debe haber amplio margen de carrera (>300u) desde el punto de pausa hasta el obstáculo
    assertTrue(firstObstacleX - (pausedX + config.orcWidth) > 300f)

    // Mientras esté pausado, update() y jump() no deben mover nada
    engine.jump()
    repeat(10) { engine.update(0.03f) }
    assertEquals(GamePhase.TUTORIAL_PAUSED, engine.currentState.phase)
    assertEquals(pausedX, engine.currentState.orc.x)
    assertEquals(pausedCamX, engine.currentState.camera.x)
    assertEquals(pausedElapsed, engine.currentState.elapsedSeconds)

    // Tras reanudar, el orco avanza sin morir de inmediato durante más de 0.6s antes del obstáculo
    engine.resumeFromTutorial()
    assertEquals(GamePhase.PLAYING, engine.currentState.phase)
    assertNull(engine.currentState.activeTutorial)

    repeat(36) { engine.update(1f / 60f) }
    assertEquals(GamePhase.PLAYING, engine.currentState.phase)
    assertTrue(engine.currentState.orc.x > pausedX + 200f)
  }

  @Test
  fun multilevelTerrain_handlesSlopesAutomatically_crashesIntoUnjumpedStep_andDropsCleanly() {
    val config = GameConfig(maxLives = 5, runSpeed = 390f)
    val terrain = listOf(
      TerrainSegment(0f, 300f, 0f, 0f),
      TerrainSegment(300f, 700f, 0f, 80f),
      TerrainSegment(700f, 1100f, 80f, 30f),
      TerrainSegment(1100f, 1500f, 30f, 30f),
      // Escalón abrupto de subida (+50u) en x = 1500f
      TerrainSegment(1500f, 2200f, 80f, 80f),
    )

    val slopeLevel: (LevelId, GameConfig) -> LevelDefinition = { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = 2500f,
        finishLine = FinishLine(x = 2400f, y = 80f, width = cfg.finishLineWidth, height = cfg.finishLineHeight),
        terrainSegments = terrain,
      )
    }

    // 1. Sube y baja pendientes sin pulsar salto, pero choca contra la pared del escalón abrupto si no salta
    val crashEngine = GameEngine(config, levelFactory = slopeLevel)
    crashEngine.start()
    var maxReachedYOnSlope = 0f
    var descendedOnSlope = false
    repeat(300) {
      if (crashEngine.currentState.phase == GamePhase.PLAYING) {
        crashEngine.update(1f / 60f)
        val y = crashEngine.currentState.orc.y
        if (y > maxReachedYOnSlope) maxReachedYOnSlope = y
        if (crashEngine.currentState.orc.x in 950f..1250f && y < 60f) {
          descendedOnSlope = true
        }
      }
    }
    assertTrue("El orco debe subir automáticamente la pendiente hasta >=75u", maxReachedYOnSlope >= 75f)
    assertTrue("El orco debe descender automáticamente la pendiente sin perder pie", descendedOnSlope)
    assertEquals("Sin saltar debe chocar con el escalón abrupto", GamePhase.DYING, crashEngine.currentState.phase)

    // 2. Al saltar antes del escalón abrupto en x = 1500f, sube limpio y llega a la meta
    val jumpEngine = GameEngine(config, levelFactory = slopeLevel)
    jumpEngine.start()
    var jumpedStep = false
    repeat(500) {
      if (jumpEngine.currentState.phase == GamePhase.PLAYING) {
        val orcFront = jumpEngine.currentState.orc.x + config.orcWidth
        if (!jumpedStep && orcFront >= 1455f) {
          jumpEngine.jump()
          jumpedStep = true
        }
        jumpEngine.update(1f / 60f)
      }
    }
    assertEquals(GamePhase.FINISHED, jumpEngine.currentState.phase)
    assertEquals(config.maxLives, jumpEngine.currentState.lives)
  }

  @Test
  fun toxicLevel4GiantObstacles_requireDoubleJump_andFailOnSingleJump() {
    val config = GameConfig(maxLives = 5)
    val tallObstacleLevel: (LevelId, GameConfig) -> LevelDefinition = { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = 2400f,
        finishLine = FinishLine(x = 2200f, width = cfg.finishLineWidth, height = cfg.finishLineHeight),
        entities = listOf(
          ObstacleEntity(id = "tall", x = 520f, width = 62f, height = 156f, visual = ObstacleVisual.MOSSY_STONE),
        ),
      )
    }

    // Con un solo salto debe chocar contra el obstáculo gigante
    val singleJump = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_4, levelFactory = tallObstacleLevel)
    singleJump.start()
    var jumpedOnce = false
    repeat(180) {
      if (singleJump.currentState.phase == GamePhase.PLAYING) {
        if (!jumpedOnce && singleJump.currentState.orc.x >= 420f) {
          singleJump.jump()
          jumpedOnce = true
        }
        singleJump.update(1f / 60f)
      }
    }
    assertEquals(GamePhase.DYING, singleJump.currentState.phase)

    // Con doble salto encadenado debe superarlo limpio
    val doubleJump = GameEngine(config, initialLevelId = LevelId.TOXIC_LEVEL_4, levelFactory = tallObstacleLevel)
    doubleJump.start()
    var stepCount = 0
    var firstJump = false
    var secondJump = false
    while (doubleJump.currentState.phase == GamePhase.PLAYING && stepCount < 450) {
      val orc = doubleJump.currentState.orc
      val orcFront = orc.x + config.orcWidth
      if (!firstJump && orcFront >= 410f) {
        doubleJump.jump()
        firstJump = true
      } else if (firstJump && !secondJump && orc.velocityY <= 450f) {
        doubleJump.jump()
        secondJump = true
      }
      doubleJump.update(1f / 60f)
      stepCount++
    }
    assertEquals(GamePhase.FINISHED, doubleJump.currentState.phase)
    assertEquals(config.maxLives, doubleJump.currentState.lives)
  }

  @Test
  fun caveLevel3DropOffUnderLowCeiling_survivesByDropping_butDiesIfJumping() {
    val config = GameConfig(maxLives = 5)
    val dropLevel: (LevelId, GameConfig) -> LevelDefinition = { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = 2000f,
        finishLine = FinishLine(x = 1800f, y = 0f, width = cfg.finishLineWidth, height = cfg.finishLineHeight),
        terrainSegments = listOf(
          TerrainSegment(0f, 700f, 120f, 120f),
          TerrainSegment(700f, 2200f, 0f, 0f),
        ),
        ceilingZones = listOf(
          CeilingZone(id = "drop_ceil", startX = 480f, endX = 950f, ceilingY = 236f, stalactiteHeight = 32f),
        ),
      )
    }

    // 1. Dejarse caer sin saltar sobrevive el techo bajo y llega hasta el suelo y la meta
    val dropEngine = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_3, levelFactory = dropLevel)
    dropEngine.start()
    repeat(350) { dropEngine.update(1f / 60f) }
    assertEquals(GamePhase.FINISHED, dropEngine.currentState.phase)
    assertEquals(config.maxLives, dropEngine.currentState.lives)

    // 2. Intentar saltar en la zona de caída golpea las estalactitas del techo y mata al orco
    val jumpEngine = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_3, levelFactory = dropLevel)
    jumpEngine.start()
    var jumped = false
    repeat(200) {
      if (jumpEngine.currentState.phase == GamePhase.PLAYING) {
        if (!jumped && jumpEngine.currentState.orc.x >= 560f) {
          jumpEngine.jump()
          jumped = true
        }
        jumpEngine.update(1f / 60f)
      }
    }
    assertEquals(GamePhase.DYING, jumpEngine.currentState.phase)
    assertEquals(config.maxLives - 1, jumpEngine.currentState.lives)
  }

  @Test
  fun fallingIntoSpikePit_pullsOrcDownAndTriggersDeath() {
    val config = GameConfig(maxLives = 5, deathDurationSeconds = 0.5f)
    val engine = GameEngine(config) { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = cfg.levelLength,
        finishLine = FinishLine(x = cfg.levelLength, width = 36f, height = 150f),
        spikePits = listOf(
          SpikePitEntity(id = "pit_1", x = 30f, width = 92f, depth = 54f, spikeHeight = 26f, isLong = false),
        ),
      )
    }

    engine.start()
    var wentBelowGround = false
    repeat(20) {
      if (engine.currentState.phase == GamePhase.PLAYING) {
        engine.update(0.025f)
        if (engine.currentState.orc.y < 0f) {
          wentBelowGround = true
        }
      }
    }

    assertTrue("El orco debe caer por debajo del suelo dentro del foso", wentBelowGround)
    assertEquals(GamePhase.DYING, engine.currentState.phase)
    assertEquals(4, engine.currentState.lives)
  }

  @Test
  fun caveOppressiveLowCeiling_allowsSingleJump_butKillsOnDoubleJump() {
    val config = GameConfig(maxLives = 5, deathDurationSeconds = 0.4f)
    val lowCeilingLevel: (LevelId, GameConfig) -> LevelDefinition = { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = cfg.levelLength,
        finishLine = FinishLine(x = cfg.levelLength, width = 36f, height = 150f),
        ceilingZones = listOf(
          CeilingZone(id = "low", startX = 0f, endX = 2500f, ceilingY = 230f, stalactiteHeight = 32f),
        ),
      )
    }

    val singleJumpEngine = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_2, levelFactory = lowCeilingLevel)
    singleJumpEngine.start()
    singleJumpEngine.jump()
    repeat(30) {
      singleJumpEngine.update(0.025f)
    }
    assertEquals(GamePhase.PLAYING, singleJumpEngine.currentState.phase)
    assertEquals(5, singleJumpEngine.currentState.lives)

    val doubleJumpEngine = GameEngine(config, initialLevelId = LevelId.CAVE_LEVEL_2, levelFactory = lowCeilingLevel)
    doubleJumpEngine.start()
    doubleJumpEngine.jump()
    repeat(6) { doubleJumpEngine.update(0.03f) }
    doubleJumpEngine.jump()
    repeat(15) {
      if (doubleJumpEngine.currentState.phase == GamePhase.PLAYING) {
        doubleJumpEngine.update(0.03f)
      }
    }
    assertEquals(GamePhase.DYING, doubleJumpEngine.currentState.phase)
    assertEquals(4, doubleJumpEngine.currentState.lives)
  }

  @Test
  fun losingLastLife_transitionsToGameOver_andResetRestoresEverythingCleanly() {
    val config = GameConfig(maxLives = 1, deathDurationSeconds = 0.25f, runSpeed = 400f)
    val engine = GameEngine(config) { id, cfg ->
      LevelDefinition(
        id = id,
        totalLength = cfg.levelLength,
        finishLine = FinishLine(x = cfg.levelLength, width = 36f, height = 150f),
        entities = listOf(ObstacleEntity(id = "obs", x = 50f, width = 44f, height = 50f)),
      )
    }

    engine.start()
    repeat(30) { engine.update(0.04f) }

    assertEquals(GamePhase.GAME_OVER, engine.currentState.phase)
    assertEquals(0, engine.currentState.lives)

    val customAvatar = OrcAvatar(model = OrcModel.CORSAIR, skinColor = OrcSkinColor.COPPER)
    engine.reset(orcAvatar = customAvatar, levelId = LevelId.CAVE_LEVEL_1)
    val resetState = engine.currentState
    assertEquals(GamePhase.READY, resetState.phase)
    assertEquals(1, resetState.lives)
    assertEquals(0f, resetState.orc.x)
    assertEquals(0f, resetState.orc.y)
    assertEquals(0f, resetState.orc.velocityX)
    assertEquals(0f, resetState.orc.velocityY)
    assertEquals(0f, resetState.camera.x)
    assertEquals(0f, resetState.deathTimer)
    assertEquals(0f, resetState.elapsedSeconds)
    assertNull(resetState.activeTutorial)
    assertTrue(resetState.triggeredTutorialIds.isEmpty())
    assertEquals(customAvatar, resetState.orcAvatar)
    assertEquals(LevelId.CAVE_LEVEL_1, resetState.levelId)
  }

  @Test
  fun reachingFinishLine_stopsAdvanceAndMarksFinished() {
    val config = GameConfig(orcWidth = 40f, levelLengthInOrcWidths = 50, runSpeed = 500f)
    val engine = GameEngine(config, levelFactory = ::emptyLevel)
    engine.start()

    repeat(200) { engine.update(0.04f) }

    val finished = engine.currentState
    assertEquals(GamePhase.FINISHED, finished.phase)
    assertEquals(0f, finished.orc.velocityX)
    assertFalse(finished.orc.x == 0f)
  }

  @Test
  fun allSevenLevels_areFullyPlayableFromStartToFinishWithoutTakingDamage() {
    val dt = 1f / 60f
    for (levelId in LevelId.entries) {
      val config = GameConfig()
      val engine = GameEngine(config, initialLevelId = levelId)
      engine.start()

      var pendingDoubleJump = false
      var earlyDoubleJumpForTallWall = false
      var steps = 0
      while (engine.currentState.phase != GamePhase.FINISHED && steps < 4500) {
        val state = engine.currentState
        if (state.phase == GamePhase.TUTORIAL_PAUSED) {
          engine.resumeFromTutorial()
        }

        assertFalse(
          "El orco murió en el nivel $levelId en x=${state.orc.x}, y=${state.orc.y}",
          state.phase == GamePhase.DYING || state.phase == GamePhase.GAME_OVER,
        )

        val orc = state.orc
        val orcFrontX = orc.x + orc.width
        val upcomingObstacle = state.level.entities
          .filterIsInstance<ObstacleEntity>()
          .firstOrNull {
            val triggerRange = if (it.height >= 140f) 110f else 55f
            it.x >= orc.x && it.x - orcFrontX <= triggerRange
          }
        val upcomingShortPit = state.level.spikePits
          .firstOrNull { !it.isLong && it.x >= orc.x - 10f && it.x - orcFrontX <= 25f }
        val upcomingLongPit = state.level.spikePits
          .firstOrNull { it.isLong && it.x >= orc.x - 10f && it.x - orcFrontX <= 30f }
        val upcomingAbruptStepX = state.level.terrainSegments
          .zipWithNext()
          .firstOrNull { (left, right) ->
            right.startY - left.endY > 10f &&
              right.startX >= orc.x &&
              right.startX - orcFrontX <= 42f
          }

        val isTallObstacle = upcomingObstacle != null && upcomingObstacle.height >= 140f
        val requiresDoubleJump = isTallObstacle || upcomingLongPit != null

        if (orc.isGrounded && (upcomingObstacle != null || upcomingShortPit != null || upcomingLongPit != null || upcomingAbruptStepX != null)) {
          engine.jump()
          pendingDoubleJump = requiresDoubleJump
          earlyDoubleJumpForTallWall = isTallObstacle
        } else if (!orc.isGrounded && pendingDoubleJump && orc.jumpsUsed == 1) {
          val triggerVy = if (earlyDoubleJumpForTallWall) 450f else 60f
          if (orc.velocityY <= triggerVy) {
            engine.jump()
            pendingDoubleJump = false
            earlyDoubleJumpForTallWall = false
          }
        }

        engine.update(dt)
        steps++
      }

      assertEquals(
        "El nivel $levelId debe completarse limpiamente hasta FINISHED",
        GamePhase.FINISHED,
        engine.currentState.phase,
      )
      assertEquals(config.maxLives, engine.currentState.lives)
    }
  }
}
