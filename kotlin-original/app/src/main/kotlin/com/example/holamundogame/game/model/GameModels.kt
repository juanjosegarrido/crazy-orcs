package com.example.holamundogame.game.model

import kotlin.math.abs

/**
 * Fases principales del ciclo de vida de una partida.
 */
enum class GamePhase {
  /** El orco está quieto en el punto de partida esperando a que el jugador pulse "Start". */
  READY,

  /** El nivel está en marcha: el orco avanza y el jugador puede saltar. */
  PLAYING,

  /** Pausa interactiva de tutorial: físicas y scroll detenidos hasta que el jugador toque la pantalla. */
  TUTORIAL_PAUSED,

  /** El orco ha colisionado con un peligro (roca, escalón, foso o estalactitas) y reproduce la animación de muerte. */
  DYING,

  /** El orco se ha quedado sin vidas tras morir; debe volver al Menú Principal. */
  GAME_OVER,

  /** El orco ha cruzado la meta y el avance se ha detenido. */
  FINISHED,
}

/**
 * Modelos base de orco jugables con silueta y equipamiento distintivos.
 */
enum class OrcModel(
  val displayName: String,
  val roleTitle: String,
  val description: String,
  val defaultSkin: OrcSkinColor,
  val warPaintHex: Long,
  val eyeHex: Long,
) {
  WARLORD(
    displayName = "Grimjaw",
    roleTitle = "Señor de Guerra",
    description = "Hombrera de acero con pinchos y cicatriz de batalla",
    defaultSkin = OrcSkinColor.CLASSIC_GREEN,
    warPaintHex = 0xFF8C1D18,
    eyeHex = 0xFFFFB300,
  ),
  CORSAIR(
    displayName = "Kragor",
    roleTitle = "Corsario Tuerto",
    description = "Parche de cuero en el ojo, bandana y pendiente dorado",
    defaultSkin = OrcSkinColor.DARK_ASH,
    warPaintHex = 0xFF2B221D,
    eyeHex = 0xFFFF5252,
  ),
  SHAMAN(
    displayName = "Drek'thar",
    roleTitle = "Chamán Salvaje",
    description = "Cuernos rituales en la frente y pintura mística de guerra",
    defaultSkin = OrcSkinColor.EARTH_BROWN,
    warPaintHex = 0xFF5E35B1,
    eyeHex = 0xFF4DD0E1,
  ),
  JUGGERNAUT(
    displayName = "Vorgath",
    roleTitle = "Coloso de Hierro",
    description = "Yelmo forjado con remaches y doble hombrera blindada",
    defaultSkin = OrcSkinColor.COPPER,
    warPaintHex = 0xFF37474F,
    eyeHex = 0xFFFF6E40,
  ),
}

/**
 * Variaciones personalizables de color de piel aplicables a cualquier modelo de orco.
 */
enum class OrcSkinColor(
  val displayName: String,
  val skinHex: Long,
  val skinShadowHex: Long,
  val skinHighlightHex: Long,
) {
  CLASSIC_GREEN(
    displayName = "Verde Clásico",
    skinHex = 0xFF4B6B32,
    skinShadowHex = 0xFF283B19,
    skinHighlightHex = 0xFF6B8F47,
  ),
  EARTH_BROWN(
    displayName = "Marrón Tierra",
    skinHex = 0xFF6E4B33,
    skinShadowHex = 0xFF3E2718,
    skinHighlightHex = 0xFF8C6347,
  ),
  COPPER(
    displayName = "Cobrizo",
    skinHex = 0xFF8F492C,
    skinShadowHex = 0xFF522514,
    skinHighlightHex = 0xFFB0613E,
  ),
  DARK_ASH(
    displayName = "Ceniza Oscura",
    skinHex = 0xFF535E4B,
    skinShadowHex = 0xFF2D3428,
    skinHighlightHex = 0xFF707D66,
  ),
  TOXIC_MOSS(
    displayName = "Ácido Tóxico",
    skinHex = 0xFF5E8A2B,
    skinShadowHex = 0xFF324D14,
    skinHighlightHex = 0xFF86B848,
  ),
  BLOOD_WAR(
    displayName = "Carmesí",
    skinHex = 0xFF7C3232,
    skinShadowHex = 0xFF4A1A1A,
    skinHighlightHex = 0xFFA34B4B,
  ),
}

/**
 * Configuración visual combinada del avatar del jugador (modelo base + piel personalizada).
 */
data class OrcAvatar(
  val model: OrcModel = OrcModel.WARLORD,
  val skinColor: OrcSkinColor = model.defaultSkin,
)

/**
 * Biomas o mundos disponibles en el Menú Principal.
 */
enum class BiomeId(
  val displayName: String,
  val subtitle: String,
  val levelCount: Int,
) {
  TOXIC_LANDS(
    displayName = "Tierras Tóxicas",
    subtitle = "4 niveles • Ruinas ácidas, troncos, piedras y fosos",
    levelCount = 4,
  ),
  CAVES(
    displayName = "Cuevas",
    subtitle = "3 niveles • Estalagmitas, terreno multinivel y techos letales",
    levelCount = 3,
  ),
}

/**
 * Niveles jugables organizados por bioma y orden de desbloqueo.
 */
enum class LevelId(
  val biome: BiomeId,
  val levelNumber: Int,
  val shortLabel: String,
  val displayName: String,
  val subtitle: String,
) {
  TOXIC_LEVEL_1(
    biome = BiomeId.TOXIC_LANDS,
    levelNumber = 1,
    shortLabel = "Nivel 1 • Tutorial",
    displayName = "Tierras Tóxicas • Nivel 1",
    subtitle = "Introducción: obstáculo, foso corto, doble salto y escalón",
  ),
  TOXIC_LEVEL_2(
    biome = BiomeId.TOXIC_LANDS,
    levelNumber = 2,
    shortLabel = "Nivel 2 • Estándar",
    displayName = "Tierras Tóxicas • Nivel 2",
    subtitle = "Travesía clásica entre fosos, troncos y piedras ácidas",
  ),
  TOXIC_LEVEL_3(
    biome = BiomeId.TOXIC_LANDS,
    levelNumber = 3,
    shortLabel = "Nivel 3 • Extremo",
    displayName = "Tierras Tóxicas • Nivel 3",
    subtitle = "Trampas encadenadas, cuestas y espaciado reducido",
  ),
  TOXIC_LEVEL_4(
    biome = BiomeId.TOXIC_LANDS,
    levelNumber = 4,
    shortLabel = "Nivel 4 • Colosos",
    displayName = "Tierras Tóxicas • Nivel 4",
    subtitle = "Obstáculos gigantes (+50% altura) que exigen doble salto",
  ),
  CAVE_LEVEL_1(
    biome = BiomeId.CAVES,
    levelNumber = 1,
    shortLabel = "Nivel 1 • Galerías",
    displayName = "Cuevas • Nivel 1",
    subtitle = "Bóvedas subterráneas con estalactitas y estalagmitas",
  ),
  CAVE_LEVEL_2(
    biome = BiomeId.CAVES,
    levelNumber = 2,
    shortLabel = "Nivel 2 • Abismo",
    displayName = "Cuevas • Nivel 2",
    subtitle = "Túneles bajos y opresivos de máxima tensión",
  ),
  CAVE_LEVEL_3(
    biome = BiomeId.CAVES,
    levelNumber = 3,
    shortLabel = "Nivel 3 • Sima Profunda",
    displayName = "Cuevas • Nivel 3",
    subtitle = "Terreno multinivel con caídas abruptas bajo techo letal",
  );

  val isCaveBiome: Boolean
    get() = biome == BiomeId.CAVES

  companion object {
    fun forBiome(biome: BiomeId): List<LevelId> =
      entries.filter { it.biome == biome }.sortedBy { it.levelNumber }
  }
}

/**
 * Variedad visual de obstáculos sólidos según el bioma.
 */
enum class ObstacleVisual {
  /** Tronco de madera cortado (bioma Tierras Tóxicas). */
  CUT_LOG,

  /** Piedra musgosa/ácida (bioma Tierras Tóxicas). */
  MOSSY_STONE,

  /** Gran roca cavernosa (bioma Cuevas). */
  CAVE_BOULDER,

  /** Estalagmita afilada que emerge del suelo (bioma Cuevas). */
  STALAGMITE,
}

/**
 * Segmento de terreno multinivel: plano (startY == endY) o pendiente/cuesta gradual.
 * Una discontinuidad entre `prev.endY` y `next.startY` representa un escalón abrupto o caída.
 */
data class TerrainSegment(
  val startX: Float,
  val endX: Float,
  val startY: Float,
  val endY: Float,
) {
  fun heightAt(worldX: Float): Float {
    val span = endX - startX
    if (span <= 0.0001f) return endY
    val t = ((worldX - startX) / span).coerceIn(0f, 1f)
    return startY + (endY - startY) * t
  }

  val isSlope: Boolean
    get() = abs(endY - startY) > 0.5f
}

/**
 * Disparador de pausa interactiva de tutorial en una coordenada del mundo.
 */
data class TutorialTrigger(
  val id: String,
  val triggerX: Float,
  val title: String,
  val message: String,
)

/**
 * Parámetros físicos y dimensionales del juego (en unidades lógicas del mundo).
 */
data class GameConfig(
  val orcWidth: Float = 44f,
  val orcHeight: Float = 52f,
  val levelLengthInOrcWidths: Int = 180,
  val runSpeed: Float = 390f,
  val gravity: Float = -3400f,
  val jumpVelocity: Float = 960f,
  val doubleJumpVelocity: Float = 880f,
  val maxJumps: Int = 2,
  val maxLives: Int = 5,
  val deathDurationSeconds: Float = 0.72f,
  val finishLineWidth: Float = 36f,
  val finishLineHeight: Float = 150f,
) {
  /** Longitud total estándar del nivel en unidades del mundo. */
  val levelLength: Float
    get() = orcWidth * levelLengthInOrcWidths
}

/**
 * Estado físico y de animación del personaje principal.
 */
data class OrcState(
  val x: Float = 0f,
  val y: Float = 0f,
  val width: Float,
  val height: Float,
  val velocityX: Float = 0f,
  val velocityY: Float = 0f,
  val isGrounded: Boolean = true,
  val jumpsUsed: Int = 0,
  val maxJumps: Int = 2,
  val animTime: Float = 0f,
) {
  val canJump: Boolean
    get() = isGrounded || jumpsUsed < maxJumps
}

/**
 * Estado de la cámara 2D en coordenadas del mundo.
 */
data class CameraState(
  val x: Float = 0f,
  val y: Float = 0f,
  val viewportWidth: Float = 0f,
  val viewportHeight: Float = 0f,
)

/**
 * Entidad base extensible para elementos del nivel.
 */
sealed interface LevelEntity {
  val id: String
  val x: Float
  val y: Float
  val width: Float
  val height: Float

  /**
   * Comprueba si la caja delimitadora de esta entidad se solapa con la del orco.
   */
  fun collidesWith(orc: OrcState, inset: Float = 0f): Boolean {
    val orcLeft = orc.x + inset
    val orcRight = orc.x + orc.width - inset
    val orcBottom = orc.y + inset
    val orcTop = orc.y + orc.height - inset

    val entLeft = x + inset * 0.5f
    val entRight = x + width - inset * 0.5f
    val entBottom = y
    val entTop = y + height - inset * 0.5f

    return orcLeft < entRight &&
      orcRight > entLeft &&
      orcBottom < entTop &&
      orcTop > entBottom
  }
}

/**
 * Elemento de meta al final del recorrido.
 */
data class FinishLine(
  override val id: String = "meta",
  override val x: Float,
  override val y: Float = 0f,
  override val width: Float,
  override val height: Float,
) : LevelEntity

/**
 * Obstáculo sólido en el suelo (tronco, piedra o estalagmita) que el orco debe saltar.
 */
data class ObstacleEntity(
  override val id: String,
  override val x: Float,
  override val y: Float = 0f,
  override val width: Float,
  override val height: Float,
  val visual: ObstacleVisual? = null,
) : LevelEntity

/**
 * Trampa de pinchos hundida formando un foso (pit) por debajo del nivel del suelo local ([baseY]).
 */
data class SpikePitEntity(
  val id: String,
  val x: Float,
  val width: Float,
  val baseY: Float = 0f,
  val depth: Float = 54f,
  val spikeHeight: Float = 26f,
  val isLong: Boolean,
) {
  /** Altura Y donde comienzan las puntas de los pinchos en el fondo del foso. */
  val spikeTopY: Float
    get() = baseY - depth + spikeHeight

  /** Comprueba si el centro horizontal del orco está sobre el foso (sin suelo bajo sus pies). */
  fun isOrcOverPit(orc: OrcState): Boolean {
    val orcCenterX = orc.x + orc.width * 0.5f
    return orcCenterX > x + 4f && orcCenterX < x + width - 4f
  }

  /** Comprueba si el orco ha caído lo suficiente dentro del foso como para pincharse. */
  fun collidesWithSpikes(orc: OrcState): Boolean {
    val orcLeft = orc.x + 8f
    val orcRight = orc.x + orc.width - 8f
    val overlapsX = orcRight > x + 4f && orcLeft < x + width - 4f
    return overlapsX && orc.y <= spikeTopY
  }
}

/**
 * Zona de techo con estalactitas para niveles subterráneos (Cuevas).
 *
 * @property ceilingY Altura base del techo rocoso en coordenadas absolutas del mundo.
 * @property stalactiteHeight Longitud de las estalactitas que cuelgan hacia abajo desde [ceilingY].
 */
data class CeilingZone(
  val id: String,
  val startX: Float,
  val endX: Float,
  val ceilingY: Float,
  val stalactiteHeight: Float = 30f,
) {
  /** Altura letal de las puntas de las estalactitas. */
  val lethalTipY: Float
    get() = ceilingY - stalactiteHeight

  fun collidesWith(orc: OrcState): Boolean {
    val orcLeft = orc.x + 6f
    val orcRight = orc.x + orc.width - 6f
    val overlapsX = orcRight > startX && orcLeft < endX
    return overlapsX && (orc.y + orc.height) >= lethalTipY
  }
}

/**
 * Placeholder extensible para futuros enemigos.
 */
data class EnemyEntity(
  override val id: String,
  override val x: Float,
  override val y: Float = 0f,
  override val width: Float,
  override val height: Float,
  val speedX: Float = 0f,
) : LevelEntity

/**
 * Definición completa del nivel actual, incluyendo el perfil del terreno multinivel.
 */
data class LevelDefinition(
  val id: LevelId = LevelId.TOXIC_LEVEL_1,
  val totalLength: Float,
  val finishLine: FinishLine,
  val entities: List<LevelEntity> = emptyList(),
  val spikePits: List<SpikePitEntity> = emptyList(),
  val ceilingZones: List<CeilingZone> = emptyList(),
  val tutorialTriggers: List<TutorialTrigger> = emptyList(),
  val terrainSegments: List<TerrainSegment> = listOf(
    TerrainSegment(startX = -800f, endX = totalLength + 1200f, startY = 0f, endY = 0f),
  ),
) {
  /** Devuelve el segmento de terreno activo para la coordenada [worldX]. */
  fun segmentAt(worldX: Float): TerrainSegment? {
    if (terrainSegments.isEmpty()) return null
    return terrainSegments.firstOrNull { worldX >= it.startX && worldX < it.endX }
      ?: if (worldX < terrainSegments.first().startX) terrainSegments.first() else terrainSegments.last()
  }

  /** Devuelve la altura Y del suelo en [worldX]. */
  fun groundHeightAt(worldX: Float): Float {
    return segmentAt(worldX)?.heightAt(worldX) ?: 0f
  }
}

/**
 * Instantánea inmutable del estado del mundo lista para ser renderizada por la UI.
 */
data class GameWorldState(
  val phase: GamePhase,
  val orcAvatar: OrcAvatar = OrcAvatar(),
  val levelId: LevelId = LevelId.TOXIC_LEVEL_1,
  val config: GameConfig,
  val orc: OrcState,
  val camera: CameraState,
  val level: LevelDefinition,
  val lives: Int = config.maxLives,
  val deathTimer: Float = 0f,
  val elapsedSeconds: Float = 0f,
  val activeTutorial: TutorialTrigger? = null,
  val triggeredTutorialIds: Set<String> = emptySet(),
) {
  /** Progreso normalizado [0f, 1f] desde el inicio hasta la meta. */
  val progress: Float
    get() = if (level.totalLength <= 0f) 0f else (orc.x / level.totalLength).coerceIn(0f, 1f)

  /** Progreso normalizado [0f, 1f] de la animación de muerte. */
  val deathProgress: Float
    get() = if (config.deathDurationSeconds <= 0f) 1f else (deathTimer / config.deathDurationSeconds).coerceIn(0f, 1f)
}
