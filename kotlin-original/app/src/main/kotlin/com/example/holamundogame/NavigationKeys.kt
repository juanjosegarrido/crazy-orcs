package com.example.holamundogame

import androidx.navigation3.runtime.NavKey
import kotlinx.serialization.Serializable

@Serializable data object MainMenu : NavKey

@Serializable data object AvatarSelection : NavKey

@Serializable
data class LevelSelector(
  val biomeName: String,
) : NavKey

@Serializable
data class Game(
  val orcModelName: String,
  val orcSkinName: String,
  val levelIdName: String,
  val runId: Long,
) : NavKey
