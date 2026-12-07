package com.example.holamundogame.ui.menu

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.holamundogame.data.PlayerProgressState
import com.example.holamundogame.game.model.BiomeId
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.ui.game.drawOrcHeadIcon
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import com.example.holamundogame.ui.theme.HolaMundoGameTheme

/**
 * Submenú de Selector de Niveles para un bioma específico ("Tierras Tóxicas" o "Cuevas").
 * Muestra niveles desbloqueados/bloqueados y preselecciona automáticamente el nivel más alto
 * alcanzado y superado por el jugador (Nivel 1 por defecto si aún no ha completado ninguno).
 */
@Composable
fun LevelSelectorScreen(
  biome: BiomeId,
  progressState: PlayerProgressState,
  onStartLevel: (LevelId) -> Unit,
  onBack: () -> Unit,
  modifier: Modifier = Modifier,
) {
  val biomeLevels = remember(biome) { LevelId.forBiome(biome) }
  val highestCompleted = progressState.getHighestCompleted(biome)
  var selectedLevel by remember(biome, highestCompleted) {
    mutableStateOf(progressState.getSmartPreselectedLevel(biome))
  }

  LaunchedEffect(biome, highestCompleted) {
    selectedLevel = progressState.getSmartPreselectedLevel(biome)
  }

  val skyColors = if (biome == BiomeId.CAVES) {
    listOf(CrazyOrcPalette.CaveSkyTop, CrazyOrcPalette.CaveSkyMid, CrazyOrcPalette.CaveSkyHorizon)
  } else {
    listOf(CrazyOrcPalette.ToxicSkyTop, CrazyOrcPalette.ToxicSkyMid, CrazyOrcPalette.ToxicSkyHorizon)
  }

  Box(
    modifier = modifier
      .fillMaxSize()
      .background(Brush.verticalGradient(colors = skyColors)),
  ) {
    Column(
      modifier = Modifier
        .fillMaxSize()
        .safeDrawingPadding()
        .padding(horizontal = 24.dp, vertical = 14.dp),
      verticalArrangement = Arrangement.SpaceBetween,
    ) {
      // Barra superior: Atrás, título del mundo, avatar activo
      Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
      ) {
        OutlinedButton(
          onClick = onBack,
          modifier = Modifier.testTag("level_selector_back_button"),
          shape = RoundedCornerShape(12.dp),
          border = BorderStroke(1.5.dp, CrazyOrcPalette.GoldTrim),
          colors = ButtonDefaults.outlinedButtonColors(
            containerColor = CrazyOrcPalette.PanelDark,
            contentColor = CrazyOrcPalette.GoldBright,
          ),
          contentPadding = PaddingValues(horizontal = 18.dp, vertical = 8.dp),
        ) {
          Text(text = "Atrás", fontWeight = FontWeight.ExtraBold, fontSize = 14.sp)
        }

        Column(horizontalAlignment = Alignment.CenterHorizontally) {
          Text(
            text = biome.displayName.uppercase(),
            color = CrazyOrcPalette.GoldBright,
            fontSize = 22.sp,
            fontWeight = FontWeight.Black,
            letterSpacing = 1.4.sp,
          )
          Text(
            text = "Superados: $highestCompleted/${biome.levelCount} • Selecciona nivel",
            color = CrazyOrcPalette.MutedText,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold,
          )
        }

        Row(
          modifier = Modifier
            .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(12.dp))
            .border(1.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(12.dp))
            .padding(horizontal = 10.dp, vertical = 6.dp),
          verticalAlignment = Alignment.CenterVertically,
        ) {
          Canvas(modifier = Modifier.size(24.dp)) {
            drawOrcHeadIcon(
              avatar = progressState.selectedAvatar,
              left = 0f,
              top = 0f,
              sizePx = size.minDimension,
            )
          }
          Spacer(modifier = Modifier.width(6.dp))
          Text(
            text = progressState.selectedAvatar.model.displayName,
            color = CrazyOrcPalette.ParchmentText,
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
          )
        }
      }

      // Lista de niveles del mundo con bloqueo progresivo
      Column(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f)
          .verticalScroll(rememberScrollState())
          .padding(vertical = 8.dp),
        verticalArrangement = Arrangement.spacedBy(8.dp, Alignment.CenterVertically),
      ) {
        biomeLevels.forEach { level ->
          val isUnlocked = progressState.isLevelUnlocked(level)
          val isCompleted = progressState.isLevelCompleted(level)
          val isSelected = level == selectedLevel && isUnlocked

          val statusLabel = when {
            !isUnlocked -> "BLOQUEADO"
            isCompleted -> "SUPERADO"
            else -> "DISPONIBLE"
          }
          val statusColor = when {
            !isUnlocked -> CrazyOrcPalette.MutedText
            isCompleted -> CrazyOrcPalette.ToxicCrustHighlight
            else -> CrazyOrcPalette.GoldBright
          }

          Row(
            modifier = Modifier
              .fillMaxWidth()
              .alpha(if (isUnlocked) 1f else 0.50f)
              .clip(RoundedCornerShape(14.dp))
              .background(
                if (isSelected) CrazyOrcPalette.PanelCard else CrazyOrcPalette.PanelDark,
              )
              .border(
                width = if (isSelected) 2.dp else 1.dp,
                color = when {
                  isSelected -> CrazyOrcPalette.GoldBright
                  isUnlocked -> CrazyOrcPalette.GoldTrim.copy(alpha = 0.55f)
                  else -> CrazyOrcPalette.RockMid
                },
                shape = RoundedCornerShape(14.dp),
              )
              .clickable(enabled = isUnlocked) { selectedLevel = level }
              .padding(horizontal = 14.dp, vertical = 9.dp)
              .testTag("level_card_${level.name}"),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween,
          ) {
            Row(
              modifier = Modifier.weight(1f),
              verticalAlignment = Alignment.CenterVertically,
              horizontalArrangement = Arrangement.spacedBy(12.dp),
            ) {
              Box(
                modifier = Modifier
                  .size(36.dp)
                  .background(
                    color = if (isSelected) CrazyOrcPalette.GoldTrim else CrazyOrcPalette.RockDark,
                    shape = RoundedCornerShape(10.dp),
                  ),
                contentAlignment = Alignment.Center,
              ) {
                Text(
                  text = if (isUnlocked) "${level.levelNumber}" else "X",
                  color = if (isSelected) CrazyOrcPalette.OrcOutline else CrazyOrcPalette.ParchmentText,
                  fontSize = 16.sp,
                  fontWeight = FontWeight.Black,
                )
              }

              Column(modifier = Modifier.weight(1f)) {
                Text(
                  text = level.shortLabel,
                  color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.ParchmentText,
                  fontSize = 15.sp,
                  fontWeight = FontWeight.ExtraBold,
                )
                Text(
                  text = if (isUnlocked) level.subtitle else "Supera el Nivel ${level.levelNumber - 1} para desbloquear",
                  color = CrazyOrcPalette.MutedText,
                  fontSize = 12.sp,
                  maxLines = 1,
                  overflow = TextOverflow.Ellipsis,
                )
              }
            }

            Box(
              modifier = Modifier
                .background(statusColor.copy(alpha = 0.16f), RoundedCornerShape(8.dp))
                .border(1.dp, statusColor.copy(alpha = 0.65f), RoundedCornerShape(8.dp))
                .padding(horizontal = 10.dp, vertical = 4.dp),
            ) {
              Text(
                text = statusLabel,
                color = statusColor,
                fontSize = 11.sp,
                fontWeight = FontWeight.ExtraBold,
              )
            }
          }
        }
      }

      // Pie con botón Comenzar
      Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
      ) {
        Text(
          text = "Nivel seleccionado: ${selectedLevel.shortLabel}",
          color = CrazyOrcPalette.ParchmentText,
          fontSize = 13.sp,
          fontWeight = FontWeight.Bold,
        )

        Button(
          onClick = { onStartLevel(selectedLevel) },
          enabled = progressState.isLevelUnlocked(selectedLevel),
          modifier = Modifier
            .testTag("comenzar_nivel_button"),
          shape = RoundedCornerShape(14.dp),
          border = BorderStroke(2.dp, CrazyOrcPalette.GoldBright),
          colors = ButtonDefaults.buttonColors(
            containerColor = CrazyOrcPalette.ToxicAction,
            contentColor = CrazyOrcPalette.ParchmentText,
          ),
          contentPadding = PaddingValues(horizontal = 34.dp, vertical = 12.dp),
        ) {
          Text(
            text = "Comenzar",
            fontSize = 18.sp,
            fontWeight = FontWeight.Black,
          )
        }
      }
    }
  }
}

@Preview(showBackground = true, widthDp = 840, heightDp = 390)
@Composable
private fun LevelSelectorScreenPreview() {
  HolaMundoGameTheme {
    LevelSelectorScreen(
      biome = BiomeId.TOXIC_LANDS,
      progressState = PlayerProgressState(
        highestCompletedByBiome = mapOf(BiomeId.TOXIC_LANDS to 1),
      ),
      onStartLevel = {},
      onBack = {},
    )
  }
}
