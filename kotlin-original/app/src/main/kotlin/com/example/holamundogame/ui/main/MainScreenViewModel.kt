package com.example.holamundogame.ui.main

import androidx.lifecycle.ViewModel
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

data class GameUiState(
  val score: Int = 0,
  val greeting: String = "¡Hola Mundo!",
) {
  val level: Int
    get() = (score / 10) + 1

  val progressToNextLevel: Float
    get() = (score % 10) / 10f
}

class MainScreenViewModel : ViewModel() {
  private val _uiState = MutableStateFlow(GameUiState())
  val uiState: StateFlow<GameUiState> = _uiState.asStateFlow()

  fun addPoints(points: Int = 1) {
    _uiState.update { current ->
      current.copy(score = current.score + points)
    }
  }

  fun resetScore() {
    _uiState.update { current ->
      current.copy(score = 0)
    }
  }
}
