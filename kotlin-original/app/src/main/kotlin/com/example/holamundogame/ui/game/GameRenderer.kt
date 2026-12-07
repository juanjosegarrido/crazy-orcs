package com.example.holamundogame.ui.game

import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.drawscope.DrawScope
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.drawscope.rotate
import androidx.compose.ui.text.TextMeasurer
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.drawText
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.example.holamundogame.game.model.CeilingZone
import com.example.holamundogame.game.model.EnemyEntity
import com.example.holamundogame.game.model.FinishLine
import com.example.holamundogame.game.model.GamePhase
import com.example.holamundogame.game.model.GameWorldState
import com.example.holamundogame.game.model.LevelEntity
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.ObstacleEntity
import com.example.holamundogame.game.model.ObstacleVisual
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.SpikePitEntity
import com.example.holamundogame.game.model.TerrainSegment
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.sin

/**
 * Renderizador modular 2D con estética de fantasía oscura realista sobre Compose Canvas.
 * Soporta múltiples escenarios (Tierras Tóxicas y Cueva), fosos hundidos, techos con
 * estalactitas y variaciones de estilo del orco fiero.
 */
internal fun DrawScope.renderGameWorld(
  world: GameWorldState,
  textMeasurer: TextMeasurer,
) {
  // Cámara más alejada para ampliar el campo de visión horizontal y vertical en terreno multinivel
  val worldToScreenScale = (size.height / 600f).coerceAtLeast(0.34f)
  val baseGroundTopY = size.height * 0.81f
  val groundTopY = baseGroundTopY + world.camera.y * worldToScreenScale
  val orcAnchorScreenX = size.width * 0.17f

  drawDarkFantasyBackground(
    levelId = world.levelId,
    cameraX = world.camera.x * worldToScreenScale,
    groundTopY = groundTopY,
  )

  drawTexturedGroundWithPits(
    levelId = world.levelId,
    terrainSegments = world.level.terrainSegments,
    spikePits = world.level.spikePits,
    cameraX = world.camera.x,
    orcAnchorScreenX = orcAnchorScreenX,
    groundTopY = groundTopY,
    scale = worldToScreenScale,
  )

  drawLevelEntities(
    levelId = world.levelId,
    entities = world.level.entities,
    finishLine = world.level.finishLine,
    cameraX = world.camera.x,
    orcAnchorScreenX = orcAnchorScreenX,
    groundTopY = groundTopY,
    scale = worldToScreenScale,
    textMeasurer = textMeasurer,
  )

  if (world.level.ceilingZones.isNotEmpty()) {
    drawCaveCeilingZones(
      ceilingZones = world.level.ceilingZones,
      cameraX = world.camera.x,
      orcAnchorScreenX = orcAnchorScreenX,
      groundTopY = groundTopY,
      scale = worldToScreenScale,
    )
  }

  val orcWidthPx = world.orc.width * worldToScreenScale
  val orcHeightPx = world.orc.height * worldToScreenScale
  val orcLeftPx = orcAnchorScreenX + (world.orc.x - world.camera.x) * worldToScreenScale
  val orcTopPx = groundTopY - world.orc.y * worldToScreenScale - orcHeightPx

  drawFierceOrc(
    avatar = world.orcAvatar,
    left = orcLeftPx,
    top = orcTopPx,
    width = orcWidthPx,
    height = orcHeightPx,
    animTime = world.orc.animTime,
    isGrounded = world.orc.isGrounded,
    jumpsUsed = world.orc.jumpsUsed,
    isDying = world.phase == GamePhase.DYING,
    deathProgress = world.deathProgress,
  )
}

/**
 * Dibuja fondos atmosféricos de fantasía oscura con capas de parallax.
 */
private fun DrawScope.drawDarkFantasyBackground(
  levelId: LevelId,
  cameraX: Float,
  groundTopY: Float,
) {
  if (!levelId.isCaveBiome) {
    drawRect(
      brush = Brush.verticalGradient(
        colors = listOf(
          CrazyOrcPalette.ToxicSkyTop,
          CrazyOrcPalette.ToxicSkyMid,
          CrazyOrcPalette.ToxicSkyHorizon,
        ),
        startY = 0f,
        endY = groundTopY,
      ),
      size = Size(size.width, groundTopY),
    )

    // Luna pálida velada por bruma tóxica
    val moonCenter = Offset(size.width * 0.78f - (cameraX * 0.02f) % 120f, size.height * 0.22f)
    drawCircle(
      brush = Brush.radialGradient(
        colors = listOf(
          Color(0x55B8C98A),
          Color(0x18546E2F),
          Color.Transparent,
        ),
        center = moonCenter,
        radius = size.height * 0.28f,
      ),
      radius = size.height * 0.28f,
      center = moonCenter,
    )
    drawCircle(
      color = Color(0xFFB7C4A1).copy(alpha = 0.65f),
      radius = size.height * 0.065f,
      center = moonCenter,
    )

    // Siluetas de ruinas y riscos lejanos (parallax lento)
    val ruinPeriod = 300f
    val ruinOffset = (cameraX * 0.22f) % ruinPeriod
    val farPath = Path().apply {
      var mx = -ruinOffset - ruinPeriod
      moveTo(mx, groundTopY)
      var idx = 0
      while (mx < size.width + ruinPeriod) {
        val h = 75f + ((idx * 37) % 60)
        lineTo(mx + ruinPeriod * 0.25f, groundTopY - h * 0.7f)
        lineTo(mx + ruinPeriod * 0.35f, groundTopY - h)
        lineTo(mx + ruinPeriod * 0.48f, groundTopY - h * 0.92f)
        lineTo(mx + ruinPeriod * 0.65f, groundTopY - h * 0.45f)
        lineTo(mx + ruinPeriod, groundTopY)
        mx += ruinPeriod
        idx++
      }
      close()
    }
    drawPath(farPath, color = CrazyOrcPalette.RuinFar)

    // Cordilleras más cercanas
    val nearPeriod = 220f
    val nearOffset = (cameraX * 0.42f) % nearPeriod
    val nearPath = Path().apply {
      var rx = -nearOffset - nearPeriod
      moveTo(rx, groundTopY)
      var idx = 0
      while (rx < size.width + nearPeriod) {
        val h = 42f + ((idx * 29) % 36)
        lineTo(rx + nearPeriod * 0.35f, groundTopY - h)
        lineTo(rx + nearPeriod * 0.65f, groundTopY - h * 0.65f)
        lineTo(rx + nearPeriod, groundTopY)
        rx += nearPeriod
        idx++
      }
      close()
    }
    drawPath(nearPath, color = CrazyOrcPalette.RuinNear)

    // Niebla tóxica baja y esporas
    drawRect(
      brush = Brush.verticalGradient(
        colors = listOf(Color.Transparent, CrazyOrcPalette.ToxicMist.copy(alpha = 0.28f)),
        startY = groundTopY - size.height * 0.20f,
        endY = groundTopY,
      ),
      topLeft = Offset(0f, groundTopY - size.height * 0.20f),
      size = Size(size.width, size.height * 0.20f),
    )

    val sporeSpacing = 130f
    val sporeScroll = (cameraX * 0.16f) % sporeSpacing
    var sx = -sporeScroll
    var sIdx = 0
    while (sx < size.width + sporeSpacing) {
      val sy = 40f + ((sIdx * 67) % (groundTopY * 0.65f).toInt().coerceAtLeast(1))
      drawCircle(
        color = CrazyOrcPalette.SporeEmber.copy(alpha = 0.35f),
        radius = 2f + (sIdx % 3),
        center = Offset(sx, sy),
      )
      sx += sporeSpacing
      sIdx++
    }
  } else {
    // Nivel 2: Cueva subterránea profunda
    drawRect(
      brush = Brush.verticalGradient(
        colors = listOf(
          CrazyOrcPalette.CaveSkyTop,
          CrazyOrcPalette.CaveSkyMid,
          CrazyOrcPalette.CaveSkyHorizon,
        ),
        startY = 0f,
        endY = groundTopY,
      ),
      size = Size(size.width, groundTopY),
    )

    // Pilares cavernosos lejanos en parallax
    val pillarPeriod = 260f
    val pillarOffset = (cameraX * 0.28f) % pillarPeriod
    var px = -pillarOffset - pillarPeriod
    var pIdx = 0
    while (px < size.width + pillarPeriod) {
      val pillarW = 48f + (pIdx % 3) * 18f
      drawRect(
        color = CrazyOrcPalette.CavePillarFar,
        topLeft = Offset(px + 40f, 0f),
        size = Size(pillarW, groundTopY),
      )
      // Veta cristalina tenue en algunos pilares
      if (pIdx % 2 == 0) {
        drawLine(
          color = CrazyOrcPalette.CaveCrystalGlow.copy(alpha = 0.25f),
          start = Offset(px + 54f, groundTopY * 0.35f),
          end = Offset(px + 66f, groundTopY * 0.62f),
          strokeWidth = 3f,
        )
      }
      px += pillarPeriod
      pIdx++
    }

    // Pilares intermedios
    val nearPillarPeriod = 340f
    val nearOffset = (cameraX * 0.48f) % nearPillarPeriod
    var nx = -nearOffset - nearPillarPeriod
    var nIdx = 0
    while (nx < size.width + nearPillarPeriod) {
      val w = 34f + (nIdx % 2) * 16f
      drawRect(
        color = CrazyOrcPalette.CavePillarNear.copy(alpha = 0.72f),
        topLeft = Offset(nx + 120f, 0f),
        size = Size(w, groundTopY),
      )
      nx += nearPillarPeriod
      nIdx++
    }
  }
}

/**
 * Dibuja el terreno multinivel (planicies, cuestas y escalones abruptos) y excava los fosos con pinchos.
 */
private fun DrawScope.drawTexturedGroundWithPits(
  levelId: LevelId,
  terrainSegments: List<TerrainSegment>,
  spikePits: List<SpikePitEntity>,
  cameraX: Float,
  orcAnchorScreenX: Float,
  groundTopY: Float,
  scale: Float,
) {
  val isCave = levelId.isCaveBiome

  val earthGradient = if (isCave) {
    listOf(CrazyOrcPalette.CaveStoneTop, CrazyOrcPalette.CaveStoneMid, CrazyOrcPalette.CaveStoneDeep)
  } else {
    listOf(CrazyOrcPalette.ToxicEarthTop, CrazyOrcPalette.ToxicEarthMid, CrazyOrcPalette.ToxicEarthDeep)
  }

  val crustColor = if (isCave) CrazyOrcPalette.CaveStoneTop else CrazyOrcPalette.ToxicCrust
  val crustHighlight = if (isCave) Color(0xFF5C6880) else CrazyOrcPalette.ToxicCrustHighlight
  val crustThickness = (11f * scale).coerceAtLeast(6f)

  val segmentsToDraw = terrainSegments.ifEmpty {
    listOf(TerrainSegment(startX = -2000f, endX = 50000f, startY = 0f, endY = 0f))
  }

  segmentsToDraw.forEachIndexed { index, segment ->
    val rawLeftPx = orcAnchorScreenX + (segment.startX - cameraX) * scale
    val segLeftPx = if (index == 0 && rawLeftPx > -40f) -40f else rawLeftPx
    val segRightPx = orcAnchorScreenX + (segment.endX - cameraX) * scale
    if (segRightPx < -60f || segLeftPx > size.width + 60f) return@forEachIndexed

    val startTopY = groundTopY - segment.startY * scale
    val endTopY = groundTopY - segment.endY * scale
    val minTopY = kotlin.math.min(startTopY, endTopY)

    val fillPath = Path().apply {
      moveTo(segLeftPx, startTopY)
      lineTo(segRightPx, endTopY)
      lineTo(segRightPx, size.height)
      lineTo(segLeftPx, size.height)
      close()
    }
    drawPath(
      path = fillPath,
      brush = Brush.verticalGradient(
        colors = earthGradient,
        startY = minTopY,
        endY = size.height,
      ),
    )

    val crustPath = Path().apply {
      moveTo(segLeftPx, startTopY)
      lineTo(segRightPx, endTopY)
      lineTo(segRightPx, endTopY + crustThickness)
      lineTo(segLeftPx, startTopY + crustThickness)
      close()
    }
    drawPath(path = crustPath, color = crustColor)
    drawLine(
      color = crustHighlight,
      start = Offset(segLeftPx, startTopY + 1.5f),
      end = Offset(segRightPx, endTopY + 1.5f),
      strokeWidth = 2.6f,
    )
  }

  // Paredes verticales visibles en escalones abruptos de subida y cortes de caída
  for (i in 0 until segmentsToDraw.lastIndex) {
    val left = segmentsToDraw[i]
    val right = segmentsToDraw[i + 1]
    val stepDelta = right.startY - left.endY
    if (abs(stepDelta) <= 8f) continue

    val wallX = orcAnchorScreenX + (right.startX - cameraX) * scale
    if (wallX < -80f || wallX > size.width + 80f) continue

    val leftSurfaceY = groundTopY - left.endY * scale
    val rightSurfaceY = groundTopY - right.startY * scale
    val topY = kotlin.math.min(leftSurfaceY, rightSurfaceY)
    val bottomY = kotlin.math.max(leftSurfaceY, rightSurfaceY)
    val wallWidth = (9f * scale).coerceAtLeast(5f)

    if (stepDelta > 0f) {
      // Escalón abrupto de subida: muro pétreo con borde de advertencia dorado/óxido
      drawRect(
        color = CrazyOrcPalette.RockDark,
        topLeft = Offset(wallX, topY),
        size = Size(wallWidth, bottomY - topY),
      )
      drawLine(
        color = CrazyOrcPalette.GoldTrim,
        start = Offset(wallX, topY),
        end = Offset(wallX, bottomY),
        strokeWidth = 3f,
      )
    } else {
      // Salto hacia abajo / caída abrupta: borde de acantilado sombreado
      drawLine(
        color = CrazyOrcPalette.OrcOutline,
        start = Offset(wallX, topY),
        end = Offset(wallX, bottomY),
        strokeWidth = 3f,
      )
    }
  }

  // Fosos hundidos (Pits): recortan el suelo desde su baseY local y muestran pinchos metálicos
  spikePits.forEach { pit ->
    val pitLeft = orcAnchorScreenX + (pit.x - cameraX) * scale
    val pitWidth = pit.width * scale
    if (pitLeft + pitWidth < -60f || pitLeft > size.width + 60f) return@forEach

    val pitTopY = groundTopY - pit.baseY * scale
    val pitDepthPx = pit.depth * scale
    val spikeHeightPx = pit.spikeHeight * scale
    val pitBottomY = (pitTopY + pitDepthPx).coerceAtMost(size.height - 4f)

    // Hueco oscuro del foso
    drawRect(
      brush = Brush.verticalGradient(
        colors = listOf(
          CrazyOrcPalette.PitWall,
          CrazyOrcPalette.PitVoid,
        ),
        startY = pitTopY,
        endY = pitBottomY,
      ),
      topLeft = Offset(pitLeft, pitTopY),
      size = Size(pitWidth, pitBottomY - pitTopY),
    )

    // Paredes laterales rocosas del foso (sensación de profundidad)
    val wallThickness = (8f * scale).coerceAtLeast(5f)
    drawRect(
      color = CrazyOrcPalette.RockMid,
      topLeft = Offset(pitLeft, pitTopY),
      size = Size(wallThickness, pitBottomY - pitTopY),
    )
    drawRect(
      color = CrazyOrcPalette.RockDark,
      topLeft = Offset(pitLeft + pitWidth - wallThickness, pitTopY),
      size = Size(wallThickness, pitBottomY - pitTopY),
    )
    // Borde superior de advertencia en el foso
    drawLine(
      color = CrazyOrcPalette.RustAccent,
      start = Offset(pitLeft, pitTopY),
      end = Offset(pitLeft, pitBottomY),
      strokeWidth = 2.5f,
    )
    drawLine(
      color = CrazyOrcPalette.RustAccent,
      start = Offset(pitLeft + pitWidth, pitTopY),
      end = Offset(pitLeft + pitWidth, pitBottomY),
      strokeWidth = 2.5f,
    )

    // Pinchos de hierro oxidado en el fondo del foso
    val innerLeft = pitLeft + wallThickness * 0.5f
    val innerWidth = (pitWidth - wallThickness).coerceAtLeast(12f)
    val spikeUnitWidth = (18f * scale).coerceAtLeast(12f)
    val count = (innerWidth / spikeUnitWidth).toInt().coerceAtLeast(3)
    val actualSpikeW = innerWidth / count
    val spikeTipY = pitBottomY - spikeHeightPx

    for (i in 0 until count) {
      val baseX = innerLeft + i * actualSpikeW
      val tipX = baseX + actualSpikeW * 0.5f
      val rightX = baseX + actualSpikeW

      // Cara iluminada (izquierda) y cara sombreada (derecha) para efecto 3D metálico
      val leftFace = Path().apply {
        moveTo(baseX, pitBottomY)
        lineTo(tipX, spikeTipY)
        lineTo(tipX, pitBottomY)
        close()
      }
      val rightFace = Path().apply {
        moveTo(tipX, pitBottomY)
        lineTo(tipX, spikeTipY)
        lineTo(rightX, pitBottomY)
        close()
      }
      drawPath(leftFace, color = CrazyOrcPalette.IronBright)
      drawPath(rightFace, color = CrazyOrcPalette.IronDark)

      // Punta manchada / oxidada
      val tipPath = Path().apply {
        moveTo(tipX - actualSpikeW * 0.14f, spikeTipY + spikeHeightPx * 0.28f)
        lineTo(tipX, spikeTipY)
        lineTo(tipX + actualSpikeW * 0.14f, spikeTipY + spikeHeightPx * 0.28f)
        close()
      }
      drawPath(tipPath, color = CrazyOrcPalette.CrimsonDanger)
    }
  }
}

/**
 * Dibuja el techo de la cueva cubierto de estalactitas afiladas (Nivel 2).
 */
private fun DrawScope.drawCaveCeilingZones(
  ceilingZones: List<CeilingZone>,
  cameraX: Float,
  orcAnchorScreenX: Float,
  groundTopY: Float,
  scale: Float,
) {
  ceilingZones.forEach { zone ->
    val leftPx = orcAnchorScreenX + (zone.startX - cameraX) * scale
    val rightPx = orcAnchorScreenX + (zone.endX - cameraX) * scale
    if (rightPx < -80f || leftPx > size.width + 80f) return@forEach

    val clampedLeft = leftPx.coerceAtLeast(-40f)
    val clampedRight = rightPx.coerceAtMost(size.width + 40f)
    val widthPx = (clampedRight - clampedLeft).coerceAtLeast(0f)
    if (widthPx <= 0f) return@forEach

    val ceilingBottomY = (groundTopY - zone.ceilingY * scale).coerceAtLeast(18f)
    val stalactitePx = zone.stalactiteHeight * scale

    // Masa rocosa del techo desde y = 0 hasta ceilingBottomY
    drawRect(
      brush = Brush.verticalGradient(
        colors = listOf(
          CrazyOrcPalette.CaveStoneDeep,
          CrazyOrcPalette.CaveStoneMid,
          CrazyOrcPalette.CaveStoneTop,
        ),
        startY = 0f,
        endY = ceilingBottomY,
      ),
      topLeft = Offset(clampedLeft, 0f),
      size = Size(widthPx, ceilingBottomY),
    )

    // Estalactitas colgantes alineadas al mundo (sin deslizar al moverse la cámara)
    val stepWorld = 28f
    val startIndex = kotlin.math.floor(((zone.startX) / stepWorld).toDouble()).toInt()
    val endIndex = kotlin.math.ceil(((zone.endX) / stepWorld).toDouble()).toInt()
    val stepPx = stepWorld * scale

    for (i in startIndex until endIndex) {
      val worldX = i * stepWorld
      val sx = orcAnchorScreenX + (worldX - cameraX) * scale
      if (sx + stepPx < -40f || sx > size.width + 40f) continue

      val variation = if (i % 3 == 0) 1.0f else if (i % 2 == 0) 0.90f else 0.82f
      val tipY = ceilingBottomY + stalactitePx * variation
      val midX = sx + stepPx * 0.5f

      val leftFacet = Path().apply {
        moveTo(sx, ceilingBottomY - 2f)
        lineTo(midX, tipY)
        lineTo(midX, ceilingBottomY - 2f)
        close()
      }
      val rightFacet = Path().apply {
        moveTo(midX, ceilingBottomY - 2f)
        lineTo(midX, tipY)
        lineTo(sx + stepPx, ceilingBottomY - 2f)
        close()
      }
      drawPath(leftFacet, color = CrazyOrcPalette.RockLight)
      drawPath(rightFacet, color = CrazyOrcPalette.RockDark)
      drawLine(
        color = Color(0xFF7D8AA1).copy(alpha = 0.45f),
        start = Offset(sx + 2f, ceilingBottomY),
        end = Offset(midX, tipY),
        strokeWidth = 1.5f,
      )
    }

    // Borde inferior del techo
    drawLine(
      color = Color(0xFF535E73),
      start = Offset(clampedLeft, ceilingBottomY),
      end = Offset(clampedRight, ceilingBottomY),
      strokeWidth = 3f,
    )
  }
}

/**
 * Dibuja obstáculos, entidades extensibles y Meta.
 */
private fun DrawScope.drawLevelEntities(
  levelId: LevelId,
  entities: List<LevelEntity>,
  finishLine: FinishLine,
  cameraX: Float,
  orcAnchorScreenX: Float,
  groundTopY: Float,
  scale: Float,
  textMeasurer: TextMeasurer,
) {
  entities.forEachIndexed { index, entity ->
    val screenX = orcAnchorScreenX + (entity.x - cameraX) * scale
    val screenW = entity.width * scale
    val screenH = entity.height * scale
    if (screenX + screenW < -80f || screenX > size.width + 80f) return@forEachIndexed
    val screenTop = groundTopY - entity.y * scale - screenH

    when (entity) {
      is ObstacleEntity -> {
        val visual = entity.visual ?: if (levelId.isCaveBiome) {
          if (index % 2 == 0) ObstacleVisual.STALAGMITE else ObstacleVisual.CAVE_BOULDER
        } else {
          if (index % 2 == 0) ObstacleVisual.CUT_LOG else ObstacleVisual.MOSSY_STONE
        }
        drawBiomeObstacle(visual, screenX, screenTop, screenW, screenH, scale)
      }
      is EnemyEntity -> {
        drawOval(
          color = CrazyOrcPalette.CrimsonDanger,
          topLeft = Offset(screenX, screenTop),
          size = Size(screenW, screenH),
        )
      }
      is FinishLine -> Unit
    }
  }

  val finishScreenX = orcAnchorScreenX + (finishLine.x - cameraX) * scale
  drawFinishLine(
    finishLine = finishLine,
    screenX = finishScreenX,
    groundTopY = groundTopY,
    scale = scale,
    textMeasurer = textMeasurer,
  )
}

/**
 * Dibuja un obstáculo sólido con estilo específico según el bioma (troncos, piedras musgosas,
 * grandes rocas cavernosas o estalagmitas afiladas).
 */
private fun DrawScope.drawBiomeObstacle(
  visual: ObstacleVisual,
  left: Float,
  top: Float,
  width: Float,
  height: Float,
  scale: Float,
) {
  when (visual) {
    ObstacleVisual.CUT_LOG -> drawCutWoodLogObstacle(left, top, width, height, scale)
    ObstacleVisual.MOSSY_STONE -> drawMossyStoneObstacle(left, top, width, height)
    ObstacleVisual.CAVE_BOULDER -> drawCaveBoulderObstacle(left, top, width, height)
    ObstacleVisual.STALAGMITE -> drawStalagmiteObstacle(left, top, width, height)
  }
}

private fun DrawScope.drawCutWoodLogObstacle(
  left: Float,
  top: Float,
  width: Float,
  height: Float,
  scale: Float,
) {
  val barkDark = Color(0xFF3E2616)
  val barkMid = Color(0xFF5D3A21)
  val barkLight = Color(0xFF784E30)
  val heartWood = Color(0xFFD6A86E)
  val ringWood = Color(0xFF9C6635)
  val cutBandH = (height * 0.22f).coerceAtMost(width * 0.48f)

  val bodyPath = Path().apply {
    moveTo(left + width * 0.05f, top + height)
    lineTo(left + width * 0.08f, top + cutBandH * 0.55f)
    lineTo(left + width * 0.92f, top + cutBandH * 0.55f)
    lineTo(left + width * 0.96f, top + height)
    close()
  }
  drawPath(bodyPath, color = barkMid)

  val rightShadow = Path().apply {
    moveTo(left + width * 0.56f, top + cutBandH * 0.55f)
    lineTo(left + width * 0.92f, top + cutBandH * 0.55f)
    lineTo(left + width * 0.96f, top + height)
    lineTo(left + width * 0.58f, top + height)
    close()
  }
  drawPath(rightShadow, color = barkDark)

  // Vetas verticales de corteza
  listOf(0.24f, 0.44f, 0.72f).forEach { rx ->
    drawLine(
      color = if (rx < 0.5f) barkLight else Color(0xFF28170C),
      start = Offset(left + width * rx, top + cutBandH * 0.9f),
      end = Offset(left + width * (rx - 0.02f), top + height - 4f * scale),
      strokeWidth = (2.6f * scale).coerceAtLeast(1.8f),
    )
  }

  // Corte diagonal/ovalado superior con anillos de crecimiento
  drawOval(
    color = barkDark,
    topLeft = Offset(left + width * 0.06f, top),
    size = Size(width * 0.88f, cutBandH),
  )
  drawOval(
    color = heartWood,
    topLeft = Offset(left + width * 0.12f, top + cutBandH * 0.12f),
    size = Size(width * 0.76f, cutBandH * 0.76f),
  )
  drawOval(
    color = ringWood,
    topLeft = Offset(left + width * 0.26f, top + cutBandH * 0.27f),
    size = Size(width * 0.48f, cutBandH * 0.46f),
    style = Stroke(width = 1.8f),
  )

  // Brote de musgo tóxico en la base del tronco
  val mossBase = Path().apply {
    moveTo(left + width * 0.05f, top + height)
    lineTo(left + width * 0.08f, top + height * 0.80f)
    lineTo(left + width * 0.34f, top + height * 0.90f)
    lineTo(left + width * 0.48f, top + height)
    close()
  }
  drawPath(mossBase, color = CrazyOrcPalette.ToxicCrust)
  drawPath(bodyPath, color = CrazyOrcPalette.OrcOutline, style = Stroke(width = 2.8f))
}

private fun DrawScope.drawMossyStoneObstacle(
  left: Float,
  top: Float,
  width: Float,
  height: Float,
) {
  val mainPath = Path().apply {
    moveTo(left + width * 0.03f, top + height)
    lineTo(left, top + height * 0.42f)
    lineTo(left + width * 0.22f, top + height * 0.08f)
    lineTo(left + width * 0.62f, top)
    lineTo(left + width * 0.94f, top + height * 0.24f)
    lineTo(left + width, top + height)
    close()
  }
  drawPath(mainPath, color = CrazyOrcPalette.RockMid)

  val shadowFacet = Path().apply {
    moveTo(left + width * 0.58f, top)
    lineTo(left + width * 0.94f, top + height * 0.24f)
    lineTo(left + width, top + height)
    lineTo(left + width * 0.52f, top + height)
    close()
  }
  drawPath(shadowFacet, color = CrazyOrcPalette.RockDark)

  val lightFacet = Path().apply {
    moveTo(left, top + height * 0.42f)
    lineTo(left + width * 0.22f, top + height * 0.08f)
    lineTo(left + width * 0.62f, top)
    lineTo(left + width * 0.42f, top + height * 0.46f)
    close()
  }
  drawPath(lightFacet, color = CrazyOrcPalette.RockLight.copy(alpha = 0.65f))

  // Manto de musgo ácido colgando desde la cima
  val mossCap = Path().apply {
    moveTo(left + width * 0.14f, top + height * 0.16f)
    lineTo(left + width * 0.22f, top + height * 0.08f)
    lineTo(left + width * 0.62f, top)
    lineTo(left + width * 0.91f, top + height * 0.22f)
    lineTo(left + width * 0.80f, top + height * 0.34f)
    lineTo(left + width * 0.56f, top + height * 0.23f)
    lineTo(left + width * 0.36f, top + height * 0.36f)
    lineTo(left + width * 0.18f, top + height * 0.28f)
    close()
  }
  drawPath(mossCap, color = CrazyOrcPalette.ToxicCrust)
  drawLine(
    color = CrazyOrcPalette.ToxicCrustHighlight,
    start = Offset(left + width * 0.24f, top + height * 0.08f),
    end = Offset(left + width * 0.61f, top + 2f),
    strokeWidth = 2.6f,
  )
  drawPath(mainPath, color = CrazyOrcPalette.OrcOutline, style = Stroke(width = 2.8f))
}

private fun DrawScope.drawCaveBoulderObstacle(
  left: Float,
  top: Float,
  width: Float,
  height: Float,
) {
  val mainPath = Path().apply {
    moveTo(left + width * 0.02f, top + height)
    lineTo(left, top + height * 0.48f)
    lineTo(left + width * 0.16f, top + height * 0.14f)
    lineTo(left + width * 0.54f, top)
    lineTo(left + width * 0.88f, top + height * 0.18f)
    lineTo(left + width, top + height * 0.56f)
    lineTo(left + width * 0.96f, top + height)
    close()
  }
  drawPath(mainPath, color = CrazyOrcPalette.CaveStoneMid)

  val shadowFacet = Path().apply {
    moveTo(left + width * 0.54f, top)
    lineTo(left + width * 0.88f, top + height * 0.18f)
    lineTo(left + width, top + height * 0.56f)
    lineTo(left + width * 0.96f, top + height)
    lineTo(left + width * 0.46f, top + height)
    close()
  }
  drawPath(shadowFacet, color = CrazyOrcPalette.CaveStoneDeep)

  val highlightFacet = Path().apply {
    moveTo(left + width * 0.06f, top + height * 0.44f)
    lineTo(left + width * 0.16f, top + height * 0.14f)
    lineTo(left + width * 0.54f, top)
    lineTo(left + width * 0.38f, top + height * 0.42f)
    close()
  }
  drawPath(highlightFacet, color = CrazyOrcPalette.CaveStoneTop.copy(alpha = 0.85f))

  drawPath(mainPath, color = CrazyOrcPalette.OrcOutline, style = Stroke(width = 2.8f))
  drawLine(
    color = CrazyOrcPalette.CaveCrystalGlow.copy(alpha = 0.85f),
    start = Offset(left + width * 0.28f, top + height * 0.22f),
    end = Offset(left + width * 0.44f, top + height * 0.58f),
    strokeWidth = 2.4f,
  )
}

private fun DrawScope.drawStalagmiteObstacle(
  left: Float,
  top: Float,
  width: Float,
  height: Float,
) {
  // Pico principal afilado que emerge del suelo de la cueva + púa lateral
  val mainSpire = Path().apply {
    moveTo(left + width * 0.08f, top + height)
    lineTo(left + width * 0.26f, top + height * 0.34f)
    lineTo(left + width * 0.46f, top)
    lineTo(left + width * 0.68f, top + height * 0.38f)
    lineTo(left + width * 0.84f, top + height)
    close()
  }
  drawPath(mainSpire, color = CrazyOrcPalette.CaveStoneTop)

  val mainShadow = Path().apply {
    moveTo(left + width * 0.46f, top)
    lineTo(left + width * 0.68f, top + height * 0.38f)
    lineTo(left + width * 0.84f, top + height)
    lineTo(left + width * 0.44f, top + height)
    close()
  }
  drawPath(mainShadow, color = CrazyOrcPalette.CaveStoneDeep)

  val sideSpire = Path().apply {
    moveTo(left + width * 0.58f, top + height)
    lineTo(left + width * 0.78f, top + height * 0.30f)
    lineTo(left + width, top + height)
    close()
  }
  drawPath(sideSpire, color = CrazyOrcPalette.CaveStoneMid)

  drawLine(
    color = CrazyOrcPalette.CaveCrystalGlow.copy(alpha = 0.9f),
    start = Offset(left + width * 0.28f, top + height * 0.36f),
    end = Offset(left + width * 0.46f, top + 2f),
    strokeWidth = 2.4f,
  )
  drawPath(mainSpire, color = CrazyOrcPalette.OrcOutline, style = Stroke(width = 2.6f))
  drawPath(sideSpire, color = CrazyOrcPalette.OrcOutline, style = Stroke(width = 2.2f))
}

/**
 * Dibuja la Meta de fantasía oscura al final del nivel (estandarte de guerra y cartel "META").
 */
private fun DrawScope.drawFinishLine(
  finishLine: FinishLine,
  screenX: Float,
  groundTopY: Float,
  scale: Float,
  textMeasurer: TextMeasurer,
) {
  val widthPx = finishLine.width * scale
  val heightPx = finishLine.height * scale
  if (screenX + widthPx * 3f < -100f || screenX - widthPx > size.width + 100f) return

  val topY = groundTopY - finishLine.y * scale - heightPx

  // Resplandor dorado de meta
  drawOval(
    color = CrazyOrcPalette.GoldTrim.copy(alpha = 0.22f),
    topLeft = Offset(screenX - widthPx * 0.5f, topY),
    size = Size(widthPx * 2.4f, heightPx),
  )

  val poleWidth = (widthPx * 0.28f).coerceAtLeast(8f)
  drawRoundRect(
    color = CrazyOrcPalette.IronBright,
    topLeft = Offset(screenX, topY),
    size = Size(poleWidth, heightPx),
    cornerRadius = CornerRadius(4f, 4f),
  )
  drawRoundRect(
    color = CrazyOrcPalette.OrcOutline,
    topLeft = Offset(screenX, topY),
    size = Size(poleWidth, heightPx),
    cornerRadius = CornerRadius(4f, 4f),
    style = Stroke(width = 3f),
  )

  val flagWidth = widthPx * 2.1f
  val flagHeight = heightPx * 0.38f
  val cols = 4
  val rows = 3
  val cellW = flagWidth / cols
  val cellH = flagHeight / rows
  for (r in 0 until rows) {
    for (c in 0 until cols) {
      val cellColor = if ((r + c) % 2 == 0) CrazyOrcPalette.GoldBright else CrazyOrcPalette.OrcOutline
      drawRect(
        color = cellColor,
        topLeft = Offset(screenX + poleWidth + c * cellW, topY + 6f + r * cellH),
        size = Size(cellW, cellH),
      )
    }
  }

  val badgeWidth = widthPx * 2.3f
  val badgeHeight = 30f * scale
  val badgeLeft = screenX - badgeWidth * 0.2f
  val badgeTop = topY - badgeHeight - 8f
  drawRoundRect(
    color = CrazyOrcPalette.PanelDark,
    topLeft = Offset(badgeLeft, badgeTop),
    size = Size(badgeWidth, badgeHeight),
    cornerRadius = CornerRadius(8f, 8f),
  )
  drawRoundRect(
    color = CrazyOrcPalette.GoldTrim,
    topLeft = Offset(badgeLeft, badgeTop),
    size = Size(badgeWidth, badgeHeight),
    cornerRadius = CornerRadius(8f, 8f),
    style = Stroke(width = 3f),
  )

  val textLayout = textMeasurer.measure(
    text = "META",
    style = TextStyle(
      color = CrazyOrcPalette.GoldBright,
      fontSize = (13f * scale).sp,
      fontWeight = FontWeight.Black,
    ),
  )
  drawText(
    textLayoutResult = textLayout,
    topLeft = Offset(
      x = badgeLeft + (badgeWidth - textLayout.size.width) / 2f,
      y = badgeTop + (badgeHeight - textLayout.size.height) / 2f,
    ),
  )
}

/**
 * Dibuja al guerrero orco fiero según su modelo base ([OrcModel]) y color de piel personalizado.
 */
fun DrawScope.drawFierceOrc(
  avatar: OrcAvatar,
  left: Float,
  top: Float,
  width: Float,
  height: Float,
  animTime: Float,
  isGrounded: Boolean,
  jumpsUsed: Int,
  isDying: Boolean = false,
  deathProgress: Float = 0f,
) {
  val skinBase = Color(avatar.skinColor.skinHex)
  val skinShadow = Color(avatar.skinColor.skinShadowHex)
  val skinHighlight = Color(avatar.skinColor.skinHighlightHex)
  val warPaint = Color(avatar.model.warPaintHex)
  val eyeGlow = Color(avatar.model.eyeHex)

  val bobOffset = if (isGrounded && !isDying) abs(sin(animTime * 14f)) * (height * 0.05f) else 0f
  val rotationDeg = when {
    isDying -> (deathProgress * 720f) % 360f
    !isGrounded && jumpsUsed >= 2 -> (animTime * 540f) % 360f
    else -> 0f
  }
  val center = Offset(left + width / 2f, top + height / 2f - bobOffset)
  val alpha = if (isDying) (1f - deathProgress * 0.65f).coerceIn(0.25f, 1f) else 1f
  val activeSkin = if (isDying && ((deathProgress * 12).toInt() % 2 == 0)) {
    CrazyOrcPalette.CrimsonDanger
  } else {
    skinBase
  }

  if (isDying) {
    val burstRadius = width * (0.5f + deathProgress * 1.15f)
    for (i in 0 until 6) {
      val angle = (i * 60f) * (Math.PI / 180.0)
      val px = center.x + cos(angle).toFloat() * burstRadius
      val py = center.y + sin(angle).toFloat() * burstRadius
      drawCircle(
        color = CrazyOrcPalette.CrimsonDanger.copy(alpha = (1f - deathProgress).coerceIn(0f, 1f)),
        radius = width * 0.12f * (1f - deathProgress * 0.5f),
        center = Offset(px, py),
      )
    }
  }

  rotate(degrees = rotationDeg, pivot = center) {
    val bodyTop = top - bobOffset

    if (!isGrounded && !isDying && jumpsUsed >= 2) {
      drawCircle(
        color = eyeGlow.copy(alpha = 0.25f),
        radius = width * 0.72f,
        center = center,
      )
    }

    // Piernas robustas con botas de cuero
    val legSwing = if (isGrounded && !isDying) sin(animTime * 18f) * (width * 0.11f) else width * 0.07f
    val legTop = bodyTop + height * 0.72f
    val legH = height * 0.28f
    drawRoundRect(
      color = CrazyOrcPalette.OrcLeather.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.20f + legSwing, legTop),
      size = Size(width * 0.24f, legH),
      cornerRadius = CornerRadius(4f, 4f),
    )
    drawRoundRect(
      color = CrazyOrcPalette.OrcLeather.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.56f - legSwing, legTop),
      size = Size(width * 0.24f, legH),
      cornerRadius = CornerRadius(4f, 4f),
    )

    // Torso acorazado con cuero y cinturón de hierro
    val torsoTop = bodyTop + height * 0.44f
    val torsoH = height * 0.34f
    drawRoundRect(
      color = skinShadow.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.12f, torsoTop),
      size = Size(width * 0.76f, torsoH),
      cornerRadius = CornerRadius(width * 0.18f, width * 0.18f),
    )
    drawRoundRect(
      color = CrazyOrcPalette.OrcLeather.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.14f, torsoTop + torsoH * 0.38f),
      size = Size(width * 0.72f, torsoH * 0.56f),
      cornerRadius = CornerRadius(4f, 4f),
    )
    // Hebilla metálica
    drawRect(
      color = CrazyOrcPalette.IronBright.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.42f, torsoTop + torsoH * 0.48f),
      size = Size(width * 0.16f, torsoH * 0.26f),
    )

    // Hombrera característica según el modelo de orco
    drawOval(
      color = CrazyOrcPalette.OrcIron.copy(alpha = alpha),
      topLeft = Offset(left + width * 0.02f, torsoTop - height * 0.04f),
      size = Size(width * 0.32f, height * 0.20f),
    )
    if (avatar.model == OrcModel.WARLORD || avatar.model == OrcModel.JUGGERNAUT) {
      val shoulderSpike = Path().apply {
        moveTo(left + width * 0.10f, torsoTop)
        lineTo(left + width * 0.02f, torsoTop - height * 0.12f)
        lineTo(left + width * 0.22f, torsoTop - height * 0.02f)
        close()
      }
      drawPath(shoulderSpike, color = CrazyOrcPalette.IronBright.copy(alpha = alpha))
    }
    if (avatar.model == OrcModel.JUGGERNAUT) {
      drawOval(
        color = CrazyOrcPalette.OrcIron.copy(alpha = alpha),
        topLeft = Offset(left + width * 0.66f, torsoTop - height * 0.04f),
        size = Size(width * 0.32f, height * 0.20f),
      )
      val rightSpike = Path().apply {
        moveTo(left + width * 0.90f, torsoTop)
        lineTo(left + width * 0.98f, torsoTop - height * 0.12f)
        lineTo(left + width * 0.78f, torsoTop - height * 0.02f)
        close()
      }
      drawPath(rightSpike, color = CrazyOrcPalette.IronBright.copy(alpha = alpha))
    } else if (avatar.model == OrcModel.SHAMAN) {
      // Totem de hueso en la hombrera
      drawCircle(
        color = CrazyOrcPalette.OrcTusk.copy(alpha = alpha),
        radius = width * 0.07f,
        center = Offset(left + width * 0.16f, torsoTop + height * 0.04f),
      )
    }

    // Orejas rasgadas y puntiagudas
    val leftEar = Path().apply {
      moveTo(left + width * 0.18f, bodyTop + height * 0.22f)
      lineTo(left - width * 0.10f, bodyTop + height * 0.10f)
      lineTo(left + width * 0.16f, bodyTop + height * 0.34f)
      close()
    }
    val rightEar = Path().apply {
      moveTo(left + width * 0.82f, bodyTop + height * 0.22f)
      lineTo(left + width * 1.10f, bodyTop + height * 0.10f)
      lineTo(left + width * 0.84f, bodyTop + height * 0.34f)
      close()
    }
    drawPath(leftEar, color = skinShadow.copy(alpha = alpha))
    drawPath(rightEar, color = skinShadow.copy(alpha = alpha))

    if (avatar.model == OrcModel.CORSAIR) {
      // Pendiente dorado en oreja derecha
      drawCircle(
        color = CrazyOrcPalette.GoldBright.copy(alpha = alpha),
        radius = width * 0.045f,
        center = Offset(left + width * 0.96f, bodyTop + height * 0.25f),
      )
    }

    // Cabeza fiera con sombreado muscular
    val headLeft = left + width * 0.14f
    val headTop = bodyTop + height * 0.04f
    val headW = width * 0.72f
    val headH = height * 0.48f
    drawRoundRect(
      color = activeSkin.copy(alpha = alpha),
      topLeft = Offset(headLeft, headTop),
      size = Size(headW, headH),
      cornerRadius = CornerRadius(width * 0.18f, width * 0.18f),
    )
    // Sombra inferior de mandíbula
    drawRoundRect(
      color = skinShadow.copy(alpha = 0.55f * alpha),
      topLeft = Offset(headLeft + headW * 0.06f, headTop + headH * 0.55f),
      size = Size(headW * 0.88f, headH * 0.42f),
      cornerRadius = CornerRadius(width * 0.12f, width * 0.12f),
    )
    // Luz en la frente
    drawOval(
      color = skinHighlight.copy(alpha = 0.50f * alpha),
      topLeft = Offset(headLeft + headW * 0.20f, headTop + headH * 0.08f),
      size = Size(headW * 0.60f, headH * 0.22f),
    )
    // Contorno oscuro
    drawRoundRect(
      color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
      topLeft = Offset(headLeft, headTop),
      size = Size(headW, headH),
      cornerRadius = CornerRadius(width * 0.18f, width * 0.18f),
      style = Stroke(width = 2.5f),
    )

    // Rasgos superiores característicos del modelo base
    when (avatar.model) {
      OrcModel.WARLORD -> {
        drawRect(
          color = warPaint.copy(alpha = 0.85f * alpha),
          topLeft = Offset(headLeft + headW * 0.10f, headTop + headH * 0.18f),
          size = Size(headW * 0.80f, headH * 0.13f),
        )
        drawLine(
          color = CrazyOrcPalette.OrcScar.copy(alpha = alpha),
          start = Offset(headLeft + headW * 0.24f, headTop + headH * 0.24f),
          end = Offset(headLeft + headW * 0.36f, headTop + headH * 0.58f),
          strokeWidth = 2.2f,
        )
      }
      OrcModel.CORSAIR -> {
        // Bandana oscura con lazos traseros
        val bandanaTail = Path().apply {
          moveTo(headLeft + headW * 0.05f, headTop + headH * 0.14f)
          lineTo(headLeft - headW * 0.24f, headTop + headH * 0.02f)
          lineTo(headLeft - headW * 0.12f, headTop + headH * 0.26f)
          close()
        }
        drawPath(bandanaTail, color = CrazyOrcPalette.OrcLeather.copy(alpha = alpha))
        drawRoundRect(
          color = CrazyOrcPalette.OrcLeather.copy(alpha = alpha),
          topLeft = Offset(headLeft, headTop - headH * 0.04f),
          size = Size(headW, headH * 0.28f),
          cornerRadius = CornerRadius(width * 0.12f, width * 0.12f),
        )
      }
      OrcModel.SHAMAN -> {
        // Cuernos rituales de hueso sobre la frente y marcas místicas
        val leftHorn = Path().apply {
          moveTo(headLeft + headW * 0.20f, headTop + headH * 0.08f)
          lineTo(headLeft + headW * 0.06f, headTop - headH * 0.28f)
          lineTo(headLeft + headW * 0.32f, headTop + headH * 0.06f)
          close()
        }
        val rightHorn = Path().apply {
          moveTo(headLeft + headW * 0.80f, headTop + headH * 0.08f)
          lineTo(headLeft + headW * 0.94f, headTop - headH * 0.28f)
          lineTo(headLeft + headW * 0.68f, headTop + headH * 0.06f)
          close()
        }
        drawPath(leftHorn, color = CrazyOrcPalette.OrcTusk.copy(alpha = alpha))
        drawPath(rightHorn, color = CrazyOrcPalette.OrcTusk.copy(alpha = alpha))
        drawLine(
          color = warPaint.copy(alpha = 0.90f * alpha),
          start = Offset(headLeft + headW * 0.24f, headTop + headH * 0.56f),
          end = Offset(headLeft + headW * 0.16f, headTop + headH * 0.72f),
          strokeWidth = 2.6f,
        )
        drawLine(
          color = warPaint.copy(alpha = 0.90f * alpha),
          start = Offset(headLeft + headW * 0.76f, headTop + headH * 0.56f),
          end = Offset(headLeft + headW * 0.84f, headTop + headH * 0.72f),
          strokeWidth = 2.6f,
        )
      }
      OrcModel.JUGGERNAUT -> {
        // Yelmo de hierro con remaches
        drawRoundRect(
          color = CrazyOrcPalette.OrcIron.copy(alpha = alpha),
          topLeft = Offset(headLeft - headW * 0.03f, headTop - headH * 0.06f),
          size = Size(headW * 1.06f, headH * 0.36f),
          cornerRadius = CornerRadius(width * 0.14f, width * 0.14f),
        )
        drawCircle(
          color = CrazyOrcPalette.IronBright.copy(alpha = alpha),
          radius = width * 0.03f,
          center = Offset(headLeft + headW * 0.16f, headTop + headH * 0.10f),
        )
        drawCircle(
          color = CrazyOrcPalette.IronBright.copy(alpha = alpha),
          radius = width * 0.03f,
          center = Offset(headLeft + headW * 0.84f, headTop + headH * 0.10f),
        )
      }
    }

    // Cejas fruncidas y ojos fieros rasgados (o parche de cuero si es Corsario)
    val eyeY = headTop + headH * 0.45f
    if (avatar.model == OrcModel.CORSAIR) {
      drawLine(
        color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
        start = Offset(headLeft + headW * 0.08f, headTop + headH * 0.26f),
        end = Offset(headLeft + headW * 0.90f, headTop + headH * 0.64f),
        strokeWidth = 2.6f,
      )
      drawCircle(
        color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
        radius = width * 0.105f,
        center = Offset(headLeft + headW * 0.36f, eyeY),
      )
    } else {
      drawCircle(
        color = eyeGlow.copy(alpha = alpha),
        radius = width * 0.065f,
        center = Offset(headLeft + headW * 0.35f, eyeY),
      )
    }
    drawCircle(
      color = eyeGlow.copy(alpha = alpha),
      radius = width * 0.065f,
      center = Offset(headLeft + headW * 0.72f, eyeY),
    )
    // Cejas en V agresivas
    drawLine(
      color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
      start = Offset(headLeft + headW * 0.20f, eyeY - headH * 0.14f),
      end = Offset(headLeft + headW * 0.48f, eyeY - headH * 0.04f),
      strokeWidth = 3f,
    )
    drawLine(
      color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
      start = Offset(headLeft + headW * 0.86f, eyeY - headH * 0.14f),
      end = Offset(headLeft + headW * 0.56f, eyeY - headH * 0.04f),
      strokeWidth = 3f,
    )

    // Mandíbula inferior y grandes colmillos curvos
    val mouthY = headTop + headH * 0.80f
    drawLine(
      color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha),
      start = Offset(headLeft + headW * 0.18f, mouthY),
      end = Offset(headLeft + headW * 0.86f, mouthY),
      strokeWidth = 2.5f,
    )
    val leftTusk = Path().apply {
      moveTo(headLeft + headW * 0.22f, mouthY + 2f)
      lineTo(headLeft + headW * 0.28f, mouthY - headH * 0.30f)
      lineTo(headLeft + headW * 0.36f, mouthY + 2f)
      close()
    }
    val rightTusk = Path().apply {
      moveTo(headLeft + headW * 0.68f, mouthY + 2f)
      lineTo(headLeft + headW * 0.78f, mouthY - headH * 0.32f)
      lineTo(headLeft + headW * 0.84f, mouthY + 2f)
      close()
    }
    drawPath(leftTusk, color = CrazyOrcPalette.OrcTusk.copy(alpha = alpha))
    drawPath(rightTusk, color = CrazyOrcPalette.OrcTusk.copy(alpha = alpha))
    drawPath(leftTusk, color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha), style = Stroke(width = 1.5f))
    drawPath(rightTusk, color = CrazyOrcPalette.OrcOutline.copy(alpha = alpha), style = Stroke(width = 1.5f))
  }
}

/**
 * Dibuja la cabeza fiera del orco personalizado ([OrcAvatar]) para HUD de vidas y vistas previas.
 */
fun DrawScope.drawOrcHeadIcon(
  avatar: OrcAvatar,
  left: Float,
  top: Float,
  sizePx: Float,
) {
  val skin = Color(avatar.skinColor.skinHex)
  val shadow = Color(avatar.skinColor.skinShadowHex)
  val warPaint = Color(avatar.model.warPaintHex)
  val eyeGlow = Color(avatar.model.eyeHex)

  val leftEar = Path().apply {
    moveTo(left + sizePx * 0.18f, top + sizePx * 0.38f)
    lineTo(left, top + sizePx * 0.20f)
    lineTo(left + sizePx * 0.18f, top + sizePx * 0.56f)
    close()
  }
  val rightEar = Path().apply {
    moveTo(left + sizePx * 0.82f, top + sizePx * 0.38f)
    lineTo(left + sizePx, top + sizePx * 0.20f)
    lineTo(left + sizePx * 0.82f, top + sizePx * 0.56f)
    close()
  }
  drawPath(leftEar, color = shadow)
  drawPath(rightEar, color = shadow)

  drawRoundRect(
    color = skin,
    topLeft = Offset(left + sizePx * 0.14f, top + sizePx * 0.14f),
    size = Size(sizePx * 0.72f, sizePx * 0.74f),
    cornerRadius = CornerRadius(sizePx * 0.18f, sizePx * 0.18f),
  )
  drawRoundRect(
    color = CrazyOrcPalette.OrcOutline,
    topLeft = Offset(left + sizePx * 0.14f, top + sizePx * 0.14f),
    size = Size(sizePx * 0.72f, sizePx * 0.74f),
    cornerRadius = CornerRadius(sizePx * 0.18f, sizePx * 0.18f),
    style = Stroke(width = 1.8f),
  )

  when (avatar.model) {
    OrcModel.WARLORD -> {
      drawRect(
        color = warPaint,
        topLeft = Offset(left + sizePx * 0.20f, top + sizePx * 0.26f),
        size = Size(sizePx * 0.60f, sizePx * 0.10f),
      )
    }
    OrcModel.CORSAIR -> {
      drawRoundRect(
        color = CrazyOrcPalette.OrcLeather,
        topLeft = Offset(left + sizePx * 0.14f, top + sizePx * 0.12f),
        size = Size(sizePx * 0.72f, sizePx * 0.20f),
        cornerRadius = CornerRadius(sizePx * 0.10f, sizePx * 0.10f),
      )
    }
    OrcModel.SHAMAN -> {
      val hornL = Path().apply {
        moveTo(left + sizePx * 0.24f, top + sizePx * 0.18f)
        lineTo(left + sizePx * 0.14f, top)
        lineTo(left + sizePx * 0.34f, top + sizePx * 0.18f)
        close()
      }
      val hornR = Path().apply {
        moveTo(left + sizePx * 0.76f, top + sizePx * 0.18f)
        lineTo(left + sizePx * 0.86f, top)
        lineTo(left + sizePx * 0.66f, top + sizePx * 0.18f)
        close()
      }
      drawPath(hornL, color = CrazyOrcPalette.OrcTusk)
      drawPath(hornR, color = CrazyOrcPalette.OrcTusk)
    }
    OrcModel.JUGGERNAUT -> {
      drawRoundRect(
        color = CrazyOrcPalette.OrcIron,
        topLeft = Offset(left + sizePx * 0.12f, top + sizePx * 0.12f),
        size = Size(sizePx * 0.76f, sizePx * 0.26f),
        cornerRadius = CornerRadius(sizePx * 0.12f, sizePx * 0.12f),
      )
    }
  }

  if (avatar.model == OrcModel.CORSAIR) {
    drawCircle(color = CrazyOrcPalette.OrcOutline, radius = sizePx * 0.095f, center = Offset(left + sizePx * 0.38f, top + sizePx * 0.48f))
  } else {
    drawCircle(color = eyeGlow, radius = sizePx * 0.065f, center = Offset(left + sizePx * 0.38f, top + sizePx * 0.48f))
  }
  drawCircle(color = eyeGlow, radius = sizePx * 0.065f, center = Offset(left + sizePx * 0.64f, top + sizePx * 0.48f))

  // Colmillos
  val tuskL = Path().apply {
    moveTo(left + sizePx * 0.28f, top + sizePx * 0.78f)
    lineTo(left + sizePx * 0.34f, top + sizePx * 0.58f)
    lineTo(left + sizePx * 0.40f, top + sizePx * 0.78f)
    close()
  }
  val tuskR = Path().apply {
    moveTo(left + sizePx * 0.60f, top + sizePx * 0.78f)
    lineTo(left + sizePx * 0.66f, top + sizePx * 0.58f)
    lineTo(left + sizePx * 0.72f, top + sizePx * 0.78f)
    close()
  }
  drawPath(tuskL, color = CrazyOrcPalette.OrcTusk)
  drawPath(tuskR, color = CrazyOrcPalette.OrcTusk)
}
