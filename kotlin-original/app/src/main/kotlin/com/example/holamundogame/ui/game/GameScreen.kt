package com.example.holamundogame.ui.game

import androidx.compose.animation.core.Animatable
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.runtime.withFrameNanos
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.changedToDown
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.layout.onSizeChanged
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.rememberTextMeasurer
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.holamundogame.game.model.GamePhase
import com.example.holamundogame.game.model.GameWorldState
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import com.example.holamundogame.ui.theme.HolaMundoGameTheme
import kotlinx.coroutines.launch
import kotlin.math.roundToInt

/**
 * Pantalla de juego en formato horizontal (Landscape).
 * Gestiona el bucle de animación por frame, los controles táctiles en la mitad derecha
 * con feedback visual dinámico en (X, Y), el HUD limpio y la pausa interactiva de tutorial.
 */
@Composable
fun GameScreen(
  orcAvatar: OrcAvatar,
  levelId: LevelId,
  runId: Long,
  onLevelCompleted: (LevelId) -> Unit,
  onNextLevel: (LevelId) -> Unit,
  onBackToLevelSelector: () -> Unit,
  onBackToMenu: () -> Unit,
  modifier: Modifier = Modifier,
  viewModel: GameViewModel = viewModel { GameViewModel() },
) {
  LaunchedEffect(runId, orcAvatar, levelId) {
    viewModel.ensureSessionInitialized(
      orcAvatar = orcAvatar,
      levelId = levelId,
      runId = runId,
    )
  }

  val worldState by viewModel.worldState.collectAsStateWithLifecycle()
  var gameOverHandled by remember(runId) { mutableStateOf(false) }
  var completionReported by remember(runId) { mutableStateOf(false) }

  LaunchedEffect(worldState.phase, runId) {
    if (worldState.phase == GamePhase.GAME_OVER && !gameOverHandled) {
      gameOverHandled = true
      onBackToMenu()
      return@LaunchedEffect
    }
    if (worldState.phase == GamePhase.FINISHED && !completionReported) {
      completionReported = true
      onLevelCompleted(worldState.levelId)
      return@LaunchedEffect
    }
    if (worldState.phase != GamePhase.PLAYING && worldState.phase != GamePhase.DYING) {
      return@LaunchedEffect
    }
    var lastFrameNanos = withFrameNanos { it }
    while (worldState.phase == GamePhase.PLAYING || worldState.phase == GamePhase.DYING) {
      val currentNanos = withFrameNanos { it }
      val dt = (currentNanos - lastFrameNanos) / 1_000_000_000f
      lastFrameNanos = currentNanos
      viewModel.stepFrame(dt)
    }
  }

  val nextLevelId = remember(worldState.levelId) {
    val biomeLevels = LevelId.forBiome(worldState.levelId.biome)
    biomeLevels.firstOrNull { it.levelNumber == worldState.levelId.levelNumber + 1 }
  }

  GameScreenContent(
    worldState = worldState,
    nextLevelId = nextLevelId,
    onViewportChanged = viewModel::updateViewport,
    onStartClick = viewModel::startLevel,
    onResumeTutorial = viewModel::resumeTutorial,
    onJumpClick = viewModel::jump,
    onRestartClick = viewModel::restartLevel,
    onNextLevelClick = { next -> onNextLevel(next) },
    onBackToLevelSelector = {
      viewModel.restartLevel()
      onBackToLevelSelector()
    },
    onBackToMenu = {
      viewModel.restartLevel()
      onBackToMenu()
    },
    modifier = modifier,
  )
}

@Composable
internal fun GameScreenContent(
  worldState: GameWorldState,
  nextLevelId: LevelId? = null,
  onViewportChanged: (Float, Float) -> Unit,
  onStartClick: () -> Unit,
  onResumeTutorial: () -> Unit,
  onJumpClick: () -> Unit,
  onRestartClick: () -> Unit,
  onNextLevelClick: (LevelId) -> Unit = {},
  onBackToLevelSelector: () -> Unit = {},
  onBackToMenu: () -> Unit,
  modifier: Modifier = Modifier,
) {
  val textMeasurer = rememberTextMeasurer()

  // Estado del indicador circular dinámico en la última coordenada (X, Y) pulsada
  var lastJumpTapPosition by remember { mutableStateOf<Offset?>(null) }
  var jumpFeedbackSequence by remember { mutableIntStateOf(0) }
  val feedbackAlpha = remember { Animatable(0f) }
  val feedbackScale = remember { Animatable(1f) }

  LaunchedEffect(worldState.phase) {
    if (worldState.phase == GamePhase.READY || worldState.phase == GamePhase.FINISHED) {
      lastJumpTapPosition = null
      feedbackAlpha.snapTo(0f)
    }
  }

  LaunchedEffect(jumpFeedbackSequence) {
    if (jumpFeedbackSequence == 0) return@LaunchedEffect
    feedbackAlpha.snapTo(0.85f)
    feedbackScale.snapTo(0.82f)
    launch {
      feedbackScale.animateTo(
        targetValue = 1.25f,
        animationSpec = tween(durationMillis = 220, easing = FastOutSlowInEasing),
      )
    }
    feedbackAlpha.animateTo(
      targetValue = 0f,
      animationSpec = tween(durationMillis = 680, easing = FastOutSlowInEasing),
    )
  }

  Box(
    modifier = modifier
      .fillMaxSize()
      .testTag("game_touch_surface")
      .onSizeChanged { size ->
        onViewportChanged(size.width.toFloat(), size.height.toFloat())
      }
      // Zona táctil derecha: cualquier pulsación en x >= mitad de pantalla acciona salto / doble salto
      .pointerInput(worldState.phase) {
        if (worldState.phase != GamePhase.PLAYING) return@pointerInput
        awaitPointerEventScope {
          while (true) {
            val event = awaitPointerEvent()
            val rightHalfThreshold = size.width * 0.5f
            event.changes.forEach { change ->
              if (change.changedToDown() && !change.isConsumed && change.position.x >= rightHalfThreshold) {
                change.consume()
                lastJumpTapPosition = change.position
                jumpFeedbackSequence++
                onJumpClick()
              }
            }
          }
        }
      },
  ) {
    // Escenario y personaje 2D
    Canvas(modifier = Modifier.fillMaxSize()) {
      renderGameWorld(
        world = worldState,
        textMeasurer = textMeasurer,
      )
    }

    // Indicador visual translúcido dinámico en las coordenadas (X, Y) de la última pulsación de salto
    Canvas(modifier = Modifier.fillMaxSize()) {
      val tapPos = lastJumpTapPosition
      val alpha = feedbackAlpha.value
      if (tapPos != null && alpha > 0.01f) {
        val baseRadius = 38.dp.toPx()
        val ringRadius = baseRadius * feedbackScale.value

        drawCircle(
          color = CrazyOrcPalette.GoldTrim.copy(alpha = 0.25f * alpha),
          radius = ringRadius * 1.18f,
          center = tapPos,
        )
        drawCircle(
          color = CrazyOrcPalette.PanelDark.copy(alpha = 0.45f * alpha),
          radius = baseRadius,
          center = tapPos,
        )
        drawCircle(
          color = CrazyOrcPalette.GoldBright.copy(alpha = 0.85f * alpha),
          radius = baseRadius,
          center = tapPos,
          style = Stroke(width = 3.dp.toPx()),
        )
        val arrowSize = 12.dp.toPx()
        val arrowPath = Path().apply {
          moveTo(tapPos.x - arrowSize, tapPos.y + arrowSize * 0.35f)
          lineTo(tapPos.x, tapPos.y - arrowSize * 0.65f)
          lineTo(tapPos.x + arrowSize, tapPos.y + arrowSize * 0.35f)
        }
        drawPath(
          path = arrowPath,
          color = CrazyOrcPalette.GoldBright.copy(alpha = 0.90f * alpha),
          style = Stroke(width = 3.5.dp.toPx(), cap = StrokeCap.Round, join = StrokeJoin.Round),
        )
      }
    }

    // HUD limpio: Menú, 5 cabezas de orco (vidas) y barra de progreso hacia la Meta (sin contador de saltos)
    Row(
      modifier = Modifier
        .fillMaxWidth()
        .safeDrawingPadding()
        .padding(horizontal = 20.dp, vertical = 12.dp)
        .align(Alignment.TopCenter),
      verticalAlignment = Alignment.CenterVertically,
      horizontalArrangement = Arrangement.SpaceBetween,
    ) {
      Row(
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.spacedBy(10.dp),
      ) {
        OutlinedButton(
          onClick = onBackToMenu,
          shape = RoundedCornerShape(10.dp),
          border = BorderStroke(1.5.dp, CrazyOrcPalette.GoldTrim),
          colors = ButtonDefaults.outlinedButtonColors(
            containerColor = CrazyOrcPalette.PanelDark,
            contentColor = CrazyOrcPalette.GoldBright,
          ),
          contentPadding = PaddingValues(horizontal = 14.dp, vertical = 6.dp),
        ) {
          Text(text = "Menú", fontWeight = FontWeight.Bold, fontSize = 13.sp)
        }

        // Contador de vidas visual: hasta 5 cabezas del orco personalizado
        Row(
          modifier = Modifier
            .testTag("lives_hud")
            .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(10.dp))
            .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(10.dp))
            .padding(horizontal = 10.dp, vertical = 6.dp),
          horizontalArrangement = Arrangement.spacedBy(4.dp),
          verticalAlignment = Alignment.CenterVertically,
        ) {
          repeat(worldState.lives) {
            Canvas(modifier = Modifier.size(24.dp)) {
              drawOrcHeadIcon(
                avatar = worldState.orcAvatar,
                left = 0f,
                top = 0f,
                sizePx = size.minDimension,
              )
            }
          }
        }
      }

      Column(
        modifier = Modifier
          .weight(1f)
          .padding(horizontal = 20.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
      ) {
        val percent = (worldState.progress * 100f).roundToInt()
        Text(
          text = "${worldState.levelId.displayName} • META: $percent%",
          color = CrazyOrcPalette.GoldBright,
          fontSize = 12.sp,
          fontWeight = FontWeight.ExtraBold,
        )
        Spacer(modifier = Modifier.height(4.dp))
        LinearProgressIndicator(
          progress = { worldState.progress },
          modifier = Modifier
            .fillMaxWidth(0.70f)
            .height(9.dp)
            .clip(RoundedCornerShape(50)),
          color = CrazyOrcPalette.ToxicCrustHighlight,
          trackColor = CrazyOrcPalette.PanelDark,
        )
      }
    }

    // Estado READY: Botón "Start" junto al orco quieto
    if (worldState.phase == GamePhase.READY) {
      Column(
        modifier = Modifier
          .align(Alignment.Center)
          .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(18.dp))
          .border(2.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(18.dp))
          .padding(horizontal = 28.dp, vertical = 18.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
      ) {
        Text(
          text = "${worldState.orcAvatar.model.displayName} • ${worldState.levelId.displayName}",
          color = CrazyOrcPalette.GoldBright,
          fontSize = 15.sp,
          fontWeight = FontWeight.Bold,
        )
        Spacer(modifier = Modifier.height(4.dp))
        Text(
          text = "Toca la mitad derecha de la pantalla para saltar / doble salto",
          color = CrazyOrcPalette.MutedText,
          fontSize = 12.sp,
        )
        Spacer(modifier = Modifier.height(14.dp))
        Button(
          onClick = onStartClick,
          modifier = Modifier
            .testTag("start_level_button")
            .border(2.dp, CrazyOrcPalette.GoldBright, RoundedCornerShape(14.dp)),
          shape = RoundedCornerShape(14.dp),
          colors = ButtonDefaults.buttonColors(
            containerColor = CrazyOrcPalette.ToxicAction,
            contentColor = CrazyOrcPalette.ParchmentText,
          ),
          contentPadding = PaddingValues(horizontal = 32.dp, vertical = 12.dp),
        ) {
          Text(
            text = "Start",
            fontSize = 20.sp,
            fontWeight = FontWeight.Black,
          )
        }
      }
    }

    // Sistema de Tutorial (Pausa Interactiva): oscurece la pantalla y reanuda al tocar en cualquier punto
    val activeTutorial = worldState.activeTutorial
    if (worldState.phase == GamePhase.TUTORIAL_PAUSED && activeTutorial != null) {
      Box(
        modifier = Modifier
          .fillMaxSize()
          .background(Color.Black.copy(alpha = 0.58f))
          .testTag("tutorial_pause_overlay")
          .pointerInput(activeTutorial.id) {
            awaitPointerEventScope {
              while (true) {
                val event = awaitPointerEvent()
                if (event.changes.any { it.changedToDown() }) {
                  event.changes.forEach { it.consume() }
                  onResumeTutorial()
                }
              }
            }
          },
        contentAlignment = Alignment.Center,
      ) {
        Column(
          modifier = Modifier
            .widthIn(max = 520.dp)
            .padding(horizontal = 24.dp)
            .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(20.dp))
            .border(2.dp, CrazyOrcPalette.GoldBright, RoundedCornerShape(20.dp))
            .padding(horizontal = 26.dp, vertical = 20.dp),
          horizontalAlignment = Alignment.CenterHorizontally,
        ) {
          Text(
            text = activeTutorial.title,
            color = CrazyOrcPalette.GoldBright,
            fontSize = 20.sp,
            fontWeight = FontWeight.Black,
            textAlign = TextAlign.Center,
          )
          Spacer(modifier = Modifier.height(10.dp))
          Text(
            text = activeTutorial.message,
            color = CrazyOrcPalette.ParchmentText,
            fontSize = 14.sp,
            lineHeight = 20.sp,
            textAlign = TextAlign.Center,
          )
          Spacer(modifier = Modifier.height(14.dp))
          Text(
            text = "Toca cualquier lugar de la pantalla para continuar",
            color = CrazyOrcPalette.ToxicCrustHighlight,
            fontSize = 13.sp,
            fontWeight = FontWeight.ExtraBold,
            textAlign = TextAlign.Center,
          )
        }
      }
    }

    // Estado FINISHED: Al cruzar o colisionar con la Meta
    if (worldState.phase == GamePhase.FINISHED) {
      Column(
        modifier = Modifier
          .align(Alignment.Center)
          .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(20.dp))
          .border(2.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(20.dp))
          .padding(horizontal = 30.dp, vertical = 22.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
      ) {
        Text(
          text = "¡NIVEL SUPERADO!",
          color = CrazyOrcPalette.GoldBright,
          fontSize = 25.sp,
          fontWeight = FontWeight.Black,
        )
        Spacer(modifier = Modifier.height(6.dp))
        Text(
          text = "${worldState.orcAvatar.model.displayName} conquistó ${worldState.levelId.displayName}.",
          color = CrazyOrcPalette.ParchmentText,
          fontSize = 14.sp,
        )
        Spacer(modifier = Modifier.height(18.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
          if (nextLevelId != null) {
            Button(
              onClick = { onNextLevelClick(nextLevelId) },
              modifier = Modifier.testTag("next_level_button"),
              shape = RoundedCornerShape(12.dp),
              colors = ButtonDefaults.buttonColors(
                containerColor = CrazyOrcPalette.ToxicAction,
                contentColor = CrazyOrcPalette.ParchmentText,
              ),
            ) {
              Text(text = "Siguiente Nivel", fontWeight = FontWeight.ExtraBold)
            }
          }
          Button(
            onClick = onRestartClick,
            modifier = Modifier.testTag("restart_level_button"),
            shape = RoundedCornerShape(12.dp),
            colors = ButtonDefaults.buttonColors(
              containerColor = CrazyOrcPalette.PanelCard,
              contentColor = CrazyOrcPalette.GoldBright,
            ),
          ) {
            Text(text = "Reintentar", fontWeight = FontWeight.Bold)
          }
          OutlinedButton(
            onClick = onBackToLevelSelector,
            shape = RoundedCornerShape(12.dp),
            border = BorderStroke(1.5.dp, CrazyOrcPalette.GoldTrim),
            colors = ButtonDefaults.outlinedButtonColors(contentColor = CrazyOrcPalette.GoldBright),
          ) {
            Text(text = "Niveles", fontWeight = FontWeight.Bold)
          }
        }
      }
    }
  }
}

@Preview(
  showBackground = true,
  widthDp = 840,
  heightDp = 390,
)
@Composable
private fun GameScreenReadyPreview() {
  HolaMundoGameTheme {
    val vm = GameViewModel()
    GameScreenContent(
      worldState = vm.worldState.value,
      onViewportChanged = { _, _ -> },
      onStartClick = {},
      onResumeTutorial = {},
      onJumpClick = {},
      onRestartClick = {},
      onBackToMenu = {},
    )
  }
}
