package com.example.holamundogame.ui.main

import junit.framework.TestCase.assertEquals
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.junit.Test

class MainScreenViewModelTest {
  @Test
  fun uiState_initiallyZeroScoreAndHolaMundo() = runTest {
    val viewModel = MainScreenViewModel()
    val state = viewModel.uiState.first()
    assertEquals(0, state.score)
    assertEquals("¡Hola Mundo!", state.greeting)
    assertEquals(1, state.level)
  }

  @Test
  fun addPoints_incrementsScoreAndLevel() = runTest {
    val viewModel = MainScreenViewModel()
    viewModel.addPoints(1)
    assertEquals(1, viewModel.uiState.first().score)

    viewModel.addPoints(9)
    assertEquals(10, viewModel.uiState.first().score)
    assertEquals(2, viewModel.uiState.first().level)
  }

  @Test
  fun resetScore_setsScoreToZero() = runTest {
    val viewModel = MainScreenViewModel()
    viewModel.addPoints(5)
    viewModel.resetScore()
    assertEquals(0, viewModel.uiState.first().score)
  }
}
