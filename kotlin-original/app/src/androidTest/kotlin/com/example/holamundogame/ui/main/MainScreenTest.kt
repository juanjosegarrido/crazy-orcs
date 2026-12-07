package com.example.holamundogame.ui.main

import androidx.activity.ComponentActivity
import androidx.compose.ui.test.junit4.createAndroidComposeRule
import androidx.compose.ui.test.onNodeWithTag
import androidx.compose.ui.test.onNodeWithText
import androidx.compose.ui.test.performClick
import org.junit.Rule
import org.junit.Test

/** UI tests for [com.example.holamundogame.ui.main.MainScreen]. */
class MainScreenTest {

  @get:Rule val composeTestRule = createAndroidComposeRule<ComponentActivity>()

  @Test
  fun holaMundoGreeting_and_scoreIncrement_works() {
    composeTestRule.setContent { MainScreen() }

    composeTestRule.onNodeWithText("¡Hola Mundo!").assertExists()
    composeTestRule.onNodeWithText("0").assertExists()

    composeTestRule.onNodeWithTag("add_points_button").performClick()
    composeTestRule.onNodeWithText("1").assertExists()
  }
}
