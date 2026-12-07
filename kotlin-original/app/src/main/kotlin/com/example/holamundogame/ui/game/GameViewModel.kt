package com.example.holamundogame.ui.game

import androidx.lifecycle.ViewModel
import com.example.holamundogame.game.engine.GameEngine
import com.example.holamundogame.game.model.GameConfig
import com.example.holamundogame.game.model.GameWorldState
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcAvatar
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * ViewModel de la pantalla de juego.
 * Conecta el motor físico [GameEngine] con la interfaz de Jetpack Compose y garantiza
 * un reinicio limpio de todas las variables de estado al iniciar cada partida.
 */
class GameViewModel(
  config: GameConfig = GameConfig(),
) : ViewModel() {
  private val engine = GameEngine(config)
  private val _worldState = MutableStateFlow(engine.currentState)
  val worldState: StateFlow<GameWorldState> = _worldState.asStateFlow()

  private var activeRunId: Long? = null

  /**
   * Configura el avatar personalizado y escenario de la partida y reinicia por completo el motor
   * cuando se trata de una nueva sesión ([runId] distinto).
   */
  fun ensureSessionInitialized(
    orcAvatar: OrcAvatar,
    levelId: LevelId,
    runId: Long,
  ) {
    if (activeRunId == runId) return
    activeRunId = runId
    engine.reset(orcAvatar = orcAvatar, levelId = levelId)
    _worldState.value = engine.currentState
  }

  fun updateViewport(width: Float, height: Float) {
    engine.setViewportSize(width, height)
    _worldState.value = engine.currentState
  }

  fun startLevel() {
    engine.start()
    _worldState.value = engine.currentState
  }

  fun resumeTutorial() {
    engine.resumeFromTutorial()
    _worldState.value = engine.currentState
  }

  fun jump() {
    engine.jump()
    _worldState.value = engine.currentState
  }

  fun restartLevel() {
    engine.reset()
    _worldState.value = engine.currentState
  }

  fun stepFrame(deltaTimeSeconds: Float) {
    _worldState.value = engine.update(deltaTimeSeconds)
  }
}
