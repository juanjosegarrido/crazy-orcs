package com.example.holamundogame

import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.platform.LocalContext
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.navigation3.runtime.entryProvider
import androidx.navigation3.runtime.rememberNavBackStack
import androidx.navigation3.ui.NavDisplay
import com.example.holamundogame.data.GameProgressRepository
import com.example.holamundogame.data.SharedPreferencesProgressStorage
import com.example.holamundogame.game.model.BiomeId
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.OrcSkinColor
import com.example.holamundogame.ui.game.GameScreen
import com.example.holamundogame.ui.menu.AvatarSelectionScreen
import com.example.holamundogame.ui.menu.LevelSelectorScreen
import com.example.holamundogame.ui.menu.MainMenuScreen

@Composable
fun MainNavigation() {
  val context = LocalContext.current
  val progressRepository = remember(context) {
    GameProgressRepository(SharedPreferencesProgressStorage(context))
  }
  val progressState by progressRepository.state.collectAsStateWithLifecycle()
  val backStack = rememberNavBackStack(MainMenu)

  val popCurrent: () -> Unit = {
    if (backStack.size > 1) {
      backStack.removeLastOrNull()
    }
  }

  val returnToMainMenu: () -> Unit = {
    while (backStack.size > 1 && backStack.lastOrNull() != MainMenu) {
      backStack.removeLastOrNull()
    }
  }

  NavDisplay(
    backStack = backStack,
    onBack = popCurrent,
    entryProvider =
      entryProvider {
        entry<MainMenu> {
          MainMenuScreen(
            progressState = progressState,
            onOpenAvatarSelection = {
              if (backStack.lastOrNull() != AvatarSelection) {
                backStack.add(AvatarSelection)
              }
            },
            onOpenBiome = { biome ->
              returnToMainMenu()
              backStack.add(LevelSelector(biomeName = biome.name))
            },
          )
        }
        entry<AvatarSelection> {
          AvatarSelectionScreen(
            progressState = progressState,
            onSelectModel = progressRepository::selectModel,
            onSelectSkinForModel = progressRepository::setSkinColorForModel,
            onBack = popCurrent,
          )
        }
        entry<LevelSelector> { key ->
          val biome = runCatching { BiomeId.valueOf(key.biomeName) }
            .getOrDefault(BiomeId.TOXIC_LANDS)
          LevelSelectorScreen(
            biome = biome,
            progressState = progressState,
            onStartLevel = { levelId ->
              val avatar = progressState.selectedAvatar
              backStack.add(
                Game(
                  orcModelName = avatar.model.name,
                  orcSkinName = avatar.skinColor.name,
                  levelIdName = levelId.name,
                  runId = System.nanoTime(),
                ),
              )
            },
            onBack = popCurrent,
          )
        }
        entry<Game> { key ->
          val orcModel = runCatching { OrcModel.valueOf(key.orcModelName) }
            .getOrDefault(OrcModel.WARLORD)
          val orcSkin = runCatching { OrcSkinColor.valueOf(key.orcSkinName) }
            .getOrDefault(orcModel.defaultSkin)
          val levelId = runCatching { LevelId.valueOf(key.levelIdName) }
            .getOrDefault(LevelId.TOXIC_LEVEL_1)

          GameScreen(
            orcAvatar = OrcAvatar(model = orcModel, skinColor = orcSkin),
            levelId = levelId,
            runId = key.runId,
            onLevelCompleted = { completed ->
              progressRepository.markLevelCompleted(completed)
            },
            onNextLevel = { nextLevelId ->
              while (backStack.size > 1 && backStack.lastOrNull() is Game) {
                backStack.removeLastOrNull()
              }
              backStack.add(
                Game(
                  orcModelName = orcModel.name,
                  orcSkinName = orcSkin.name,
                  levelIdName = nextLevelId.name,
                  runId = System.nanoTime(),
                ),
              )
            },
            onBackToLevelSelector = {
              while (backStack.size > 1 && backStack.lastOrNull() is Game) {
                backStack.removeLastOrNull()
              }
            },
            onBackToMenu = returnToMainMenu,
          )
        }
      },
  )
}
