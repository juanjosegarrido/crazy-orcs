package com.example.holamundogame.game.engine

import com.example.holamundogame.game.assets.GameResourcesCache
import com.example.holamundogame.game.model.CameraState
import com.example.holamundogame.game.model.EnemyEntity
import com.example.holamundogame.game.model.GameConfig
import com.example.holamundogame.game.model.GamePhase
import com.example.holamundogame.game.model.GameWorldState
import com.example.holamundogame.game.model.LevelDefinition
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.ObstacleEntity
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcState
import kotlin.math.abs

/**
 * Motor de juego 2D desacoplado de la interfaz gráfica.
 * Gestiona físicas rápidas de movimiento horizontal, terreno multinivel (pendientes y escalones abruptos),
 * gravedad, salto simple, doble salto, pausas interactivas de tutorial, fosos de pinchos,
 * techo letal con estalactitas, cámara, muerte, respawn y Game Over.
 */
class GameEngine(
  private val config: GameConfig = GameConfig(),
  initialOrcAvatar: OrcAvatar = OrcAvatar(),
  initialLevelId: LevelId = LevelId.TOXIC_LEVEL_1,
  private val levelFactory: (LevelId, GameConfig) -> LevelDefinition = GameResourcesCache::getLevelOrGenerate,
) {
  private var state: GameWorldState = createInitialState(
    lives = config.maxLives,
    orcAvatar = initialOrcAvatar,
    levelId = initialLevelId,
  )

  val currentState: GameWorldState
    get() = state

  private fun createInitialState(
    lives: Int,
    orcAvatar: OrcAvatar,
    levelId: LevelId,
    viewportWidth: Float = 0f,
    viewportHeight: Float = 0f,
  ): GameWorldState {
    val level = levelFactory(levelId, config)
    val startGroundY = level.groundHeightAt(config.orcWidth * 0.5f)
    return GameWorldState(
      phase = GamePhase.READY,
      orcAvatar = orcAvatar,
      levelId = levelId,
      config = config,
      orc = OrcState(
        x = 0f,
        y = startGroundY,
        width = config.orcWidth,
        height = config.orcHeight,
        velocityX = 0f,
        velocityY = 0f,
        isGrounded = true,
        jumpsUsed = 0,
        maxJumps = config.maxJumps,
        animTime = 0f,
      ),
      camera = CameraState(
        x = 0f,
        y = startGroundY * 0.68f,
        viewportWidth = viewportWidth,
        viewportHeight = viewportHeight,
      ),
      level = level,
      lives = lives,
      deathTimer = 0f,
      elapsedSeconds = 0f,
      activeTutorial = null,
      triggeredTutorialIds = emptySet(),
    )
  }

  fun setViewportSize(width: Float, height: Float) {
    if (width == state.camera.viewportWidth && height == state.camera.viewportHeight) return
    state = state.copy(
      camera = state.camera.copy(
        viewportWidth = width,
        viewportHeight = height,
      ),
    )
  }

  /** Inicia el avance del nivel cuando se pulsa "Start". */
  fun start() {
    if (state.phase != GamePhase.READY) return
    state = state.copy(
      phase = GamePhase.PLAYING,
      orc = state.orc.copy(velocityX = config.runSpeed),
    )
  }

  /** Reanuda la partida inmediatamente tras una pausa interactiva de tutorial. */
  fun resumeFromTutorial() {
    if (state.phase != GamePhase.TUTORIAL_PAUSED) return
    state = state.copy(
      phase = GamePhase.PLAYING,
      activeTutorial = null,
    )
  }

  /**
   * Reinicia por completo todas las variables de estado de la partida.
   */
  fun reset(
    orcAvatar: OrcAvatar = state.orcAvatar,
    levelId: LevelId = state.levelId,
  ) {
    state = createInitialState(
      lives = config.maxLives,
      orcAvatar = orcAvatar,
      levelId = levelId,
      viewportWidth = state.camera.viewportWidth,
      viewportHeight = state.camera.viewportHeight,
    )
  }

  /**
   * Ejecuta salto simple si el orco está en el suelo, o doble salto si está en el aire.
   */
  fun jump() {
    if (state.phase != GamePhase.PLAYING) return
    val orc = state.orc
    if (!orc.canJump) return

    val updatedOrc = if (orc.isGrounded) {
      orc.copy(
        velocityY = config.jumpVelocity,
        isGrounded = false,
        jumpsUsed = 1,
      )
    } else {
      orc.copy(
        velocityY = config.doubleJumpVelocity,
        isGrounded = false,
        jumpsUsed = orc.jumpsUsed + 1,
      )
    }

    state = state.copy(orc = updatedOrc)
  }

  /**
   * Avanza la simulación física un paso [deltaTimeSeconds].
   * En [GamePhase.TUTORIAL_PAUSED], detiene por completo físicas y scroll hasta reanudar.
   */
  fun update(deltaTimeSeconds: Float): GameWorldState {
    val dt = deltaTimeSeconds.coerceIn(0f, 0.05f)
    if (dt <= 0f) return state

    return when (state.phase) {
      GamePhase.PLAYING -> updatePlaying(dt)
      GamePhase.DYING -> updateDying(dt)
      GamePhase.READY,
      GamePhase.TUTORIAL_PAUSED,
      GamePhase.FINISHED,
      GamePhase.GAME_OVER -> state
    }
  }

  private fun updatePlaying(dt: Float): GameWorldState {
    val orc = state.orc
    val nextX = orc.x + orc.velocityX * dt
    val nextVelocityY = orc.velocityY + config.gravity * dt
    var nextY = orc.y + nextVelocityY * dt
    var nextIsGrounded = false
    var nextJumpsUsed = orc.jumpsUsed
    var finalVelocityY = nextVelocityY

    val hitStepWall = detectAbruptStepWallCollision(prevOrc = orc, nextX = nextX, nextY = nextY)

    val candidateOrc = orc.copy(x = nextX, y = nextY)
    val overPit = state.level.spikePits.any { it.isOrcOverPit(candidateOrc) }

    if (!overPit && !hitStepWall) {
      val centerGroundY = state.level.groundHeightAt(nextX + orc.width * 0.5f)
      val frontEdgeGroundY = state.level.groundHeightAt(nextX + orc.width - 10f)
      val reachableGroundY = if (frontEdgeGroundY > centerGroundY && orc.y >= frontEdgeGroundY - 9f) {
        frontEdgeGroundY
      } else {
        centerGroundY
      }

      val maxSlopeStep = (orc.velocityX * dt * 0.75f).coerceAtLeast(10f)
      val groundDelta = reachableGroundY - orc.y

      // Seguimiento automático en pendientes graduales (cuestas arriba/abajo)
      if (orc.isGrounded && nextVelocityY <= 0f && abs(groundDelta) <= maxSlopeStep) {
        nextY = reachableGroundY
        finalVelocityY = 0f
        nextIsGrounded = true
        nextJumpsUsed = 0
      } else if (orc.y >= reachableGroundY - 9f && nextY <= reachableGroundY && nextVelocityY <= 0f) {
        // Aterrizaje normal sobre suelo plano, pendiente o parte superior de un escalón
        nextY = reachableGroundY
        finalVelocityY = 0f
        nextIsGrounded = true
        nextJumpsUsed = 0
      }
    }

    val movedOrc = orc.copy(
      x = nextX,
      y = nextY,
      velocityY = finalVelocityY,
      isGrounded = nextIsGrounded,
      jumpsUsed = nextJumpsUsed,
      animTime = orc.animTime + dt,
    )

    // 1. Colisión con obstáculos sólidos en el suelo o enemigos futuros
    val hitObstacle = state.level.entities.any { entity ->
      when (entity) {
        is ObstacleEntity, is EnemyEntity -> entity.collidesWith(movedOrc, inset = 6f)
        else -> false
      }
    }

    // 2. Colisión con los pinchos dentro de un foso
    val hitPitSpikes = state.level.spikePits.any { it.collidesWithSpikes(movedOrc) }

    // 3. Colisión letal superior con las estalactitas del techo (Cuevas)
    val hitCeiling = state.level.ceilingZones.any { it.collidesWith(movedOrc) }

    if (hitStepWall || hitObstacle || hitPitSpikes || hitCeiling) {
      val remainingLives = (state.lives - 1).coerceAtLeast(0)
      val knockVelocityY = if (hitCeiling) -160f else 480f
      state = state.copy(
        phase = GamePhase.DYING,
        lives = remainingLives,
        deathTimer = 0f,
        activeTutorial = null,
        orc = movedOrc.copy(
          velocityX = 0f,
          velocityY = knockVelocityY,
          isGrounded = false,
        ),
      )
      return state
    }

    // 4. Comprobar si ha alcanzado o cruzado la Meta
    val reachedMeta = state.level.finishLine.collidesWith(movedOrc) ||
      movedOrc.x + movedOrc.width >= state.level.finishLine.x

    val resolvedOrc = if (reachedMeta) {
      movedOrc.copy(
        x = (state.level.finishLine.x - movedOrc.width).coerceAtLeast(0f),
        velocityX = 0f,
      )
    } else {
      movedOrc
    }

    val targetCameraY = state.level.groundHeightAt(resolvedOrc.x + resolvedOrc.width * 0.5f) * 0.68f
    val nextCameraY = state.camera.y + (targetCameraY - state.camera.y) * (dt * 6f).coerceIn(0f, 1f)
    val nextCamera = state.camera.copy(
      x = resolvedOrc.x,
      y = nextCameraY,
    )

    if (reachedMeta) {
      state = state.copy(
        phase = GamePhase.FINISHED,
        orc = resolvedOrc,
        camera = nextCamera,
        elapsedSeconds = state.elapsedSeconds + dt,
        activeTutorial = null,
      )
      return state
    }

    // 5. Comprobar disparadores de pausa interactiva de tutorial antes de los peligros
    val triggeredTutorial = state.level.tutorialTriggers.firstOrNull { trigger ->
      trigger.id !in state.triggeredTutorialIds && resolvedOrc.x >= trigger.triggerX
    }

    if (triggeredTutorial != null) {
      state = state.copy(
        phase = GamePhase.TUTORIAL_PAUSED,
        orc = resolvedOrc,
        camera = nextCamera,
        elapsedSeconds = state.elapsedSeconds + dt,
        activeTutorial = triggeredTutorial,
        triggeredTutorialIds = state.triggeredTutorialIds + triggeredTutorial.id,
      )
      return state
    }

    state = state.copy(
      phase = GamePhase.PLAYING,
      orc = resolvedOrc,
      camera = nextCamera,
      elapsedSeconds = state.elapsedSeconds + dt,
    )

    return state
  }

  /**
   * Comprueba si el orco choca frontalmente contra la pared vertical de un escalón abrupto de subida.
   */
  private fun detectAbruptStepWallCollision(
    prevOrc: OrcState,
    nextX: Float,
    nextY: Float,
  ): Boolean {
    val segments = state.level.terrainSegments
    if (segments.size < 2) return false

    val orcFront = nextX + prevOrc.width - 6f
    val orcBack = nextX + 6f
    val minHeight = kotlin.math.min(prevOrc.y, nextY)

    for (i in 0 until segments.lastIndex) {
      val left = segments[i]
      val right = segments[i + 1]
      val stepHeight = right.startY - left.endY
      if (stepHeight <= 10f) continue

      val stepX = right.startX
      val overlapsStepX = orcFront > stepX && orcBack < stepX + 14f
      val belowStepTop = minHeight < right.startY - 9f
      if (overlapsStepX && belowStepTop) {
        return true
      }
    }
    return false
  }

  private fun updateDying(dt: Float): GameWorldState {
    val nextDeathTimer = state.deathTimer + dt
    val orc = state.orc
    val nextVelocityY = orc.velocityY + config.gravity * dt
    val localFloor = state.level.groundHeightAt(orc.x + orc.width * 0.5f)
    val nextY = (orc.y + nextVelocityY * dt).coerceAtLeast(localFloor - orc.height * 0.8f)

    if (nextDeathTimer >= config.deathDurationSeconds) {
      state = if (state.lives > 0) {
        createInitialState(
          lives = state.lives,
          orcAvatar = state.orcAvatar,
          levelId = state.levelId,
          viewportWidth = state.camera.viewportWidth,
          viewportHeight = state.camera.viewportHeight,
        )
      } else {
        state.copy(
          phase = GamePhase.GAME_OVER,
          deathTimer = config.deathDurationSeconds,
          activeTutorial = null,
        )
      }
      return state
    }

    state = state.copy(
      deathTimer = nextDeathTimer,
      orc = orc.copy(
        y = nextY,
        velocityY = nextVelocityY,
        animTime = orc.animTime + dt,
      ),
    )
    return state
  }
}
