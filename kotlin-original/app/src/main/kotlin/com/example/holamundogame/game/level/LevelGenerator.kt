package com.example.holamundogame.game.level

import com.example.holamundogame.game.model.CeilingZone
import com.example.holamundogame.game.model.FinishLine
import com.example.holamundogame.game.model.GameConfig
import com.example.holamundogame.game.model.LevelDefinition
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.ObstacleEntity
import com.example.holamundogame.game.model.ObstacleVisual
import com.example.holamundogame.game.model.SpikePitEntity
import com.example.holamundogame.game.model.TerrainSegment
import com.example.holamundogame.game.model.TutorialTrigger

/**
 * Generador determinista de niveles para todos los biomas del juego.
 */
object LevelGenerator {

  fun createLevel(
    levelId: LevelId,
    config: GameConfig = GameConfig(),
  ): LevelDefinition = when (levelId) {
    LevelId.TOXIC_LEVEL_1 -> createToxicLevel1(config)
    LevelId.TOXIC_LEVEL_2 -> createToxicLevel2(config)
    LevelId.TOXIC_LEVEL_3 -> createToxicLevel3(config)
    LevelId.TOXIC_LEVEL_4 -> createToxicLevel4(config)
    LevelId.CAVE_LEVEL_1 -> createCaveLevel1(config)
    LevelId.CAVE_LEVEL_2 -> createCaveLevel2(config)
    LevelId.CAVE_LEVEL_3 -> createCaveLevel3(config)
  }

  /**
   * Nivel 1 (Tutorial): ritmo claro y pausado con antelación suficiente tras cada mensaje:
   * obstáculo (tronco cortado), foso corto, foso largo y salto abrupto de escalón.
   */
  private fun createToxicLevel1(config: GameConfig): LevelDefinition {
    val totalLength = 6800f
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = 5200f, startY = 0f, endY = 0f),
      TerrainSegment(startX = 5200f, endX = totalLength + 400f, startY = 52f, endY = 52f),
    )

    val entities = listOf(
      ObstacleEntity(
        id = "tut_obs_1",
        x = 1520f,
        y = 0f,
        width = 50f,
        height = 68f,
        visual = ObstacleVisual.CUT_LOG,
      ),
      ObstacleEntity(
        id = "tut_obs_plateau",
        x = 5760f,
        y = 52f,
        width = 48f,
        height = 66f,
        visual = ObstacleVisual.MOSSY_STONE,
      ),
    )

    val pits = listOf(
      SpikePitEntity(
        id = "tut_pit_short",
        x = 2670f,
        width = 122f,
        baseY = 0f,
        isLong = false,
      ),
      SpikePitEntity(
        id = "tut_pit_long",
        x = 3870f,
        width = 236f,
        baseY = 0f,
        isLong = true,
      ),
    )

    // Disparadores situados ~420u antes de cada peligro para dar tiempo real de reacción tras cerrar la pausa.
    val tutorialTriggers = listOf(
      TutorialTrigger(
        id = "tut_step_jump_obstacle",
        triggerX = 1100f,
        title = "SALTO BÁSICO",
        message = "Toca la mitad derecha de la pantalla para saltar por encima del tronco.",
      ),
      TutorialTrigger(
        id = "tut_step_short_pit",
        triggerX = 2250f,
        title = "FOSO CON PINCHOS",
        message = "¡Cuidado con el suelo! Un salto normal basta para cruzar este foso corto.",
      ),
      TutorialTrigger(
        id = "tut_step_double_jump",
        triggerX = 3450f,
        title = "DOBLE SALTO",
        message = "¡Foso largo! Pulsa de nuevo en el aire para encadenar un doble salto.",
      ),
      TutorialTrigger(
        id = "tut_step_abrupt_step",
        triggerX = 4780f,
        title = "SALTO ABRUPTO",
        message = "¡Escalón vertical en el terreno! Salta antes de llegar al muro o chocarás contra él.",
      ),
    )

    return LevelDefinition(
      id = LevelId.TOXIC_LEVEL_1,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = 6400f,
        y = 52f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      tutorialTriggers = tutorialTriggers,
      terrainSegments = terrain,
    )
  }

  /**
   * Nivel 2: experiencia estándar en las Tierras Tóxicas combinando troncos cortados, piedras musgosas y fosos.
   */
  private fun createToxicLevel2(config: GameConfig): LevelDefinition {
    val totalLength = config.levelLength
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    val entities = listOf(
      ObstacleEntity("t2_obs_1", x = 1040f, width = 46f, height = 74f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t2_obs_2", x = 1660f, width = 54f, height = 84f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t2_obs_3", x = 2820f, width = 48f, height = 78f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t2_obs_4", x = 3520f, width = 56f, height = 92f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t2_obs_5", x = 4780f, width = 50f, height = 86f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t2_obs_6", x = 5520f, width = 58f, height = 95f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t2_obs_7", x = 6780f, width = 52f, height = 88f, visual = ObstacleVisual.CUT_LOG),
    )

    val pits = listOf(
      SpikePitEntity("t2_pit_1", x = 2220f, width = 132f, isLong = false),
      SpikePitEntity("t2_pit_2", x = 4120f, width = 250f, isLong = true),
      SpikePitEntity("t2_pit_3", x = 6120f, width = 138f, isLong = false),
      SpikePitEntity("t2_pit_4", x = 7160f, width = 255f, isLong = true),
    )

    return LevelDefinition(
      id = LevelId.TOXIC_LEVEL_2,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      terrainSegments = terrain,
    )
  }

  /**
   * Nivel 3: ritmo agresivo con pendientes suaves, escalón abrupto y obstáculos densos.
   */
  private fun createToxicLevel3(config: GameConfig): LevelDefinition {
    val totalLength = 8400f
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = 1600f, startY = 0f, endY = 0f),
      TerrainSegment(startX = 1600f, endX = 2050f, startY = 0f, endY = 72f),
      TerrainSegment(startX = 2050f, endX = 3600f, startY = 72f, endY = 72f),
      TerrainSegment(startX = 3600f, endX = 3980f, startY = 72f, endY = 18f),
      TerrainSegment(startX = 3980f, endX = 5200f, startY = 18f, endY = 18f),
      // Escalón abrupto de subida (+48u)
      TerrainSegment(startX = 5200f, endX = 6400f, startY = 66f, endY = 66f),
      TerrainSegment(startX = 6400f, endX = 6780f, startY = 66f, endY = 0f),
      TerrainSegment(startX = 6780f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    val entities = listOf(
      ObstacleEntity("t3_obs_1", x = 920f, y = 0f, width = 48f, height = 84f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t3_obs_2", x = 2320f, y = 72f, width = 52f, height = 92f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t3_obs_3", x = 3240f, y = 72f, width = 48f, height = 88f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t3_obs_4", x = 4260f, y = 18f, width = 50f, height = 90f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t3_obs_5", x = 5620f, y = 66f, width = 54f, height = 96f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t3_obs_6", x = 7080f, y = 0f, width = 52f, height = 94f, visual = ObstacleVisual.CUT_LOG),
    )

    val pits = listOf(
      SpikePitEntity("t3_pit_1", x = 1240f, width = 235f, baseY = 0f, isLong = true),
      SpikePitEntity("t3_pit_2", x = 2720f, width = 142f, baseY = 72f, isLong = false),
      SpikePitEntity("t3_pit_3", x = 4680f, width = 250f, baseY = 18f, isLong = true),
      SpikePitEntity("t3_pit_4", x = 6020f, width = 138f, baseY = 66f, isLong = false),
      SpikePitEntity("t3_pit_5", x = 7540f, width = 265f, baseY = 0f, isLong = true),
    )

    return LevelDefinition(
      id = LevelId.TOXIC_LEVEL_3,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      terrainSegments = terrain,
    )
  }

  /**
   * Nivel 4 (Tierras Tóxicas): incorpora muros gigantes (~154-162u) más de un 50% más altos
   * que los obstáculos estándar, obligando a encadenar doble salto sobre terreno multinivel.
   */
  private fun createToxicLevel4(config: GameConfig): LevelDefinition {
    val totalLength = 9000f
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = 2100f, startY = 0f, endY = 0f),
      TerrainSegment(startX = 2100f, endX = 2560f, startY = 0f, endY = 82f),
      TerrainSegment(startX = 2560f, endX = 4350f, startY = 82f, endY = 82f),
      TerrainSegment(startX = 4350f, endX = 4720f, startY = 82f, endY = 20f),
      TerrainSegment(startX = 4720f, endX = 6200f, startY = 20f, endY = 20f),
      // Escalón abrupto (+50u)
      TerrainSegment(startX = 6200f, endX = 7650f, startY = 70f, endY = 70f),
      TerrainSegment(startX = 7650f, endX = 8050f, startY = 70f, endY = 0f),
      TerrainSegment(startX = 8050f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    // Altura estándar ronda 70-96u; los obstáculos altos de 154-162u superan el pico del salto simple (135.5u).
    val entities = listOf(
      ObstacleEntity("t4_obs_intro", x = 960f, y = 0f, width = 50f, height = 82f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t4_obs_tall_1", x = 1520f, y = 0f, width = 62f, height = 156f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t4_obs_mid_1", x = 2820f, y = 82f, width = 52f, height = 86f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t4_obs_tall_2", x = 3520f, y = 82f, width = 64f, height = 160f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t4_obs_tall_3", x = 5160f, y = 20f, width = 64f, height = 154f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t4_obs_mid_2", x = 6680f, y = 70f, width = 52f, height = 88f, visual = ObstacleVisual.CUT_LOG),
      ObstacleEntity("t4_obs_tall_4", x = 7240f, y = 70f, width = 66f, height = 162f, visual = ObstacleVisual.MOSSY_STONE),
      ObstacleEntity("t4_obs_end", x = 8340f, y = 0f, width = 54f, height = 92f, visual = ObstacleVisual.CUT_LOG),
    )

    val pits = listOf(
      SpikePitEntity("t4_pit_1", x = 3980f, width = 140f, baseY = 82f, isLong = false),
      SpikePitEntity("t4_pit_2", x = 5720f, width = 250f, baseY = 20f, isLong = true),
    )

    return LevelDefinition(
      id = LevelId.TOXIC_LEVEL_4,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      terrainSegments = terrain,
    )
  }

  /**
   * Cuevas Nivel 1: gruta inicial con techos de estalactitas y rocas/estalagmitas cavernosas.
   */
  private fun createCaveLevel1(config: GameConfig): LevelDefinition {
    val totalLength = config.levelLength
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    val entities = listOf(
      ObstacleEntity("c1_obs_1", x = 1040f, width = 50f, height = 70f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c1_obs_2", x = 2220f, width = 52f, height = 74f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c1_obs_3", x = 3560f, width = 54f, height = 76f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c1_obs_4", x = 5080f, width = 56f, height = 80f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c1_obs_5", x = 6380f, width = 52f, height = 72f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c1_obs_6", x = 7160f, width = 58f, height = 78f, visual = ObstacleVisual.CAVE_BOULDER),
    )

    val pits = listOf(
      SpikePitEntity("c1_pit_1", x = 1620f, width = 132f, isLong = false),
      SpikePitEntity("c1_pit_2", x = 2860f, width = 140f, isLong = false),
      SpikePitEntity("c1_pit_3", x = 4280f, width = 232f, isLong = true),
      SpikePitEntity("c1_pit_4", x = 5760f, width = 238f, isLong = true),
    )

    // Bóvedas más altas o abiertas sobre fosos largos para permitir doble salto sin tocar el techo
    val ceilings = listOf(
      CeilingZone("c1_ceil_1", startX = 750f, endX = 2480f, ceilingY = 308f, stalactiteHeight = 30f),
      CeilingZone("c1_ceil_2", startX = 2660f, endX = 4120f, ceilingY = 278f, stalactiteHeight = 32f),
      CeilingZone("c1_ceil_3", startX = 4720f, endX = 5600f, ceilingY = 256f, stalactiteHeight = 32f),
      CeilingZone("c1_ceil_4", startX = 6200f, endX = 7520f, ceilingY = 256f, stalactiteHeight = 32f),
    )

    return LevelDefinition(
      id = LevelId.CAVE_LEVEL_1,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      ceilingZones = ceilings,
      terrainSegments = terrain,
    )
  }

  /**
   * Cuevas Nivel 2: túneles más bajos y opresivos con estalagmitas y grandes bloques rocosos.
   */
  private fun createCaveLevel2(config: GameConfig): LevelDefinition {
    val totalLength = 8600f
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    val entities = listOf(
      ObstacleEntity("c2_obs_1", x = 940f, width = 50f, height = 74f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c2_obs_2", x = 2020f, width = 52f, height = 78f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c2_obs_3", x = 3180f, width = 54f, height = 76f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c2_obs_4", x = 4420f, width = 54f, height = 82f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c2_obs_5", x = 5760f, width = 56f, height = 78f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c2_obs_6", x = 6960f, width = 54f, height = 76f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c2_obs_7", x = 7880f, width = 56f, height = 80f, visual = ObstacleVisual.CAVE_BOULDER),
    )

    val pits = listOf(
      SpikePitEntity("c2_pit_1", x = 1460f, width = 138f, isLong = false),
      SpikePitEntity("c2_pit_2", x = 2580f, width = 236f, isLong = true),
      SpikePitEntity("c2_pit_3", x = 3780f, width = 240f, isLong = true),
      SpikePitEntity("c2_pit_4", x = 5120f, width = 142f, isLong = false),
      SpikePitEntity("c2_pit_5", x = 6360f, width = 245f, isLong = true),
    )

    // Techos bajos entre 240u y 264u en tramos de obstáculos/corredores, abriendo bóveda sobre fosos largos.
    val ceilings = listOf(
      CeilingZone("c2_ceil_1", startX = 680f, endX = 2400f, ceilingY = 264f, stalactiteHeight = 32f),
      CeilingZone("c2_ceil_2", startX = 2980f, endX = 3620f, ceilingY = 252f, stalactiteHeight = 34f),
      CeilingZone("c2_ceil_3", startX = 4220f, endX = 6180f, ceilingY = 244f, stalactiteHeight = 32f),
      CeilingZone("c2_ceil_4", startX = 6800f, endX = 8260f, ceilingY = 240f, stalactiteHeight = 32f),
    )

    return LevelDefinition(
      id = LevelId.CAVE_LEVEL_2,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      ceilingZones = ceilings,
      terrainSegments = terrain,
    )
  }

  /**
   * Cuevas Nivel 3: nivel avanzado con terreno multinivel, caídas abruptas (+120 -> 0)
   * y techo letal justo sobre la caída para exigir mantener los pies en el suelo al descender.
   */
  private fun createCaveLevel3(config: GameConfig): LevelDefinition {
    val totalLength = 8200f
    val terrain = listOf(
      TerrainSegment(startX = 0f, endX = 1400f, startY = 0f, endY = 0f),
      // Subida en rampa hacia la cornisa alta 1 (+120u)
      TerrainSegment(startX = 1400f, endX = 1950f, startY = 0f, endY = 120f),
      TerrainSegment(startX = 1950f, endX = 3100f, startY = 120f, endY = 120f),
      // Caída abrupta 1 (120 -> 0) en x = 3100f bajo techo letal
      TerrainSegment(startX = 3100f, endX = 4200f, startY = 0f, endY = 0f),
      // Escalón abrupto de subida (+48u) + tramo plano + rampa a cornisa 2 (+115u)
      TerrainSegment(startX = 4200f, endX = 4950f, startY = 48f, endY = 48f),
      TerrainSegment(startX = 4950f, endX = 5350f, startY = 48f, endY = 115f),
      TerrainSegment(startX = 5350f, endX = 6200f, startY = 115f, endY = 115f),
      // Caída abrupta 2 (115 -> 0) en x = 6200f bajo techo letal
      TerrainSegment(startX = 6200f, endX = totalLength + 400f, startY = 0f, endY = 0f),
    )

    val entities = listOf(
      ObstacleEntity("c3_obs_1", x = 920f, y = 0f, width = 50f, height = 74f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c3_obs_2", x = 2280f, y = 120f, width = 52f, height = 74f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c3_obs_3", x = 3680f, y = 0f, width = 52f, height = 76f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c3_obs_4", x = 4560f, y = 48f, width = 50f, height = 74f, visual = ObstacleVisual.CAVE_BOULDER),
      ObstacleEntity("c3_obs_5", x = 5620f, y = 115f, width = 48f, height = 68f, visual = ObstacleVisual.STALAGMITE),
      ObstacleEntity("c3_obs_6", x = 7420f, y = 0f, width = 54f, height = 82f, visual = ObstacleVisual.CAVE_BOULDER),
    )

    val pits = listOf(
      SpikePitEntity("c3_pit_1", x = 6780f, width = 235f, baseY = 0f, isLong = true),
    )

    // Sobre y=120 el orco mide hasta y=172; lethalTipY=204 deja paso al correr y caer, pero mata si salta.
    val ceilings = listOf(
      CeilingZone("c3_ceil_intro", startX = 680f, endX = 1320f, ceilingY = 264f, stalactiteHeight = 30f),
      CeilingZone("c3_ceil_ledge_1", startX = 2040f, endX = 2720f, ceilingY = 398f, stalactiteHeight = 30f),
      // Techo bajo sobre la caída abrupta 1 (deja caer sin saltar, mata cualquier salto antes/durante el borde)
      CeilingZone("c3_ceil_drop_1", startX = 2820f, endX = 3380f, ceilingY = 236f, stalactiteHeight = 32f),
      CeilingZone("c3_ceil_mid", startX = 4340f, endX = 5150f, ceilingY = 335f, stalactiteHeight = 30f),
      // Techo bajo sobre la caída abrupta 2 (y=115 -> y=0, orc.top=167 < lethalTipY=200)
      CeilingZone("c3_ceil_drop_2", startX = 5940f, endX = 6480f, ceilingY = 232f, stalactiteHeight = 32f),
      CeilingZone("c3_ceil_end", startX = 7160f, endX = 7820f, ceilingY = 258f, stalactiteHeight = 30f),
    )

    return LevelDefinition(
      id = LevelId.CAVE_LEVEL_3,
      totalLength = totalLength,
      finishLine = FinishLine(
        x = totalLength - 220f,
        y = 0f,
        width = config.finishLineWidth,
        height = config.finishLineHeight,
      ),
      entities = entities,
      spikePits = pits,
      ceilingZones = ceilings,
      terrainSegments = terrain,
    )
  }
}
