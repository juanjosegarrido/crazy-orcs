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
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.platform.testTag
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.holamundogame.data.PlayerProgressState
import com.example.holamundogame.game.model.BiomeId
import com.example.holamundogame.ui.game.drawFierceOrc
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import com.example.holamundogame.ui.theme.HolaMundoGameTheme

/**
 * Pantalla de Menú Principal en formato horizontal (Landscape).
 * Permite acceder a la pantalla dedicada de Selección/Personalización de Avatar
 * y elegir un mundo/bioma ("Tierras Tóxicas" o "Cuevas") para abrir su Selector de Niveles.
 */
@Composable
fun MainMenuScreen(
  progressState: PlayerProgressState,
  onOpenAvatarSelection: () -> Unit,
  onOpenBiome: (BiomeId) -> Unit,
  modifier: Modifier = Modifier,
) {
  val activeAvatar = progressState.selectedAvatar

  Box(
    modifier = modifier
      .fillMaxSize()
      .background(
        Brush.verticalGradient(
          colors = listOf(
            CrazyOrcPalette.ToxicSkyTop,
            CrazyOrcPalette.ToxicSkyMid,
            CrazyOrcPalette.ToxicSkyHorizon,
          ),
        ),
      ),
  ) {
    // Fondo atmosférico de fantasía oscura y suelo de piedra
    Canvas(modifier = Modifier.fillMaxSize()) {
      val groundTop = size.height * 0.84f
      val ruinPath = Path().apply {
        moveTo(0f, groundTop)
        lineTo(size.width * 0.16f, groundTop - 75f)
        lineTo(size.width * 0.34f, groundTop - 25f)
        lineTo(size.width * 0.56f, groundTop - 95f)
        lineTo(size.width * 0.78f, groundTop - 30f)
        lineTo(size.width, groundTop - 65f)
        lineTo(size.width, groundTop)
        close()
      }
      drawPath(ruinPath, color = CrazyOrcPalette.RuinFar)

      drawRect(
        brush = Brush.verticalGradient(
          colors = listOf(CrazyOrcPalette.ToxicEarthTop, CrazyOrcPalette.ToxicEarthDeep),
          startY = groundTop,
          endY = size.height,
        ),
        topLeft = Offset(0f, groundTop),
        size = Size(size.width, size.height - groundTop),
      )
      drawRect(
        color = CrazyOrcPalette.ToxicCrust,
        topLeft = Offset(0f, groundTop),
        size = Size(size.width, 6.dp.toPx()),
      )
    }

    Row(
      modifier = Modifier
        .fillMaxSize()
        .safeDrawingPadding()
        .padding(horizontal = 24.dp, vertical = 14.dp),
      horizontalArrangement = Arrangement.spacedBy(20.dp),
      verticalAlignment = Alignment.CenterVertically,
    ) {
      // PANEL IZQUIERDO: Avatar activo y acceso a la pantalla de Selección de Avatar
      Column(
        modifier = Modifier
          .weight(0.92f)
          .fillMaxHeight()
          .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(18.dp))
          .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(18.dp))
          .padding(16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.SpaceBetween,
      ) {
        Text(
          text = "GUERRERO ACTIVO",
          color = CrazyOrcPalette.GoldBright,
          fontSize = 14.sp,
          fontWeight = FontWeight.ExtraBold,
          letterSpacing = 1.sp,
        )

        Row(
          modifier = Modifier
            .fillMaxWidth()
            .weight(1f)
            .padding(vertical = 8.dp),
          verticalAlignment = Alignment.CenterVertically,
          horizontalArrangement = Arrangement.Center,
        ) {
          Box(
            modifier = Modifier
              .size(116.dp)
              .background(CrazyOrcPalette.PanelCard, RoundedCornerShape(16.dp))
              .border(2.dp, Color(activeAvatar.skinColor.skinHighlightHex), RoundedCornerShape(16.dp))
              .padding(12.dp),
            contentAlignment = Alignment.Center,
          ) {
            Canvas(modifier = Modifier.fillMaxSize()) {
              val orcW = size.width * 0.78f
              val orcH = size.height * 0.90f
              drawFierceOrc(
                avatar = activeAvatar,
                left = (size.width - orcW) / 2f,
                top = (size.height - orcH) / 2f,
                width = orcW,
                height = orcH,
                animTime = 0f,
                isGrounded = true,
                jumpsUsed = 0,
              )
            }
          }

          Spacer(modifier = Modifier.width(14.dp))

          Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Text(
              text = activeAvatar.model.displayName,
              color = CrazyOrcPalette.ParchmentText,
              fontSize = 21.sp,
              fontWeight = FontWeight.Black,
            )
            Text(
              text = activeAvatar.model.roleTitle,
              color = CrazyOrcPalette.GoldBright,
              fontSize = 13.sp,
              fontWeight = FontWeight.Bold,
            )
            Text(
              text = "Piel: ${activeAvatar.skinColor.displayName}",
              color = Color(activeAvatar.skinColor.skinHighlightHex),
              fontSize = 12.sp,
              fontWeight = FontWeight.SemiBold,
            )
          }
        }

        Button(
          onClick = onOpenAvatarSelection,
          modifier = Modifier
            .fillMaxWidth()
            .testTag("open_avatar_selection_button"),
          shape = RoundedCornerShape(14.dp),
          border = BorderStroke(1.5.dp, CrazyOrcPalette.GoldBright),
          colors = ButtonDefaults.buttonColors(
            containerColor = CrazyOrcPalette.PanelCard,
            contentColor = CrazyOrcPalette.GoldBright,
          ),
          contentPadding = PaddingValues(vertical = 12.dp),
        ) {
          Text(
            text = "Seleccionar Avatar",
            fontSize = 15.sp,
            fontWeight = FontWeight.ExtraBold,
          )
        }
      }

      // PANEL DERECHO: Título y Biomas (abren el Selector de Niveles del mundo elegido)
      Column(
        modifier = Modifier
          .weight(1.12f)
          .fillMaxHeight()
          .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(18.dp))
          .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(18.dp))
          .padding(16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.SpaceBetween,
      ) {
        Column(horizontalAlignment = Alignment.CenterHorizontally) {
          Text(
            text = "CRAZY ORCS",
            color = CrazyOrcPalette.GoldBright,
            fontSize = 26.sp,
            fontWeight = FontWeight.Black,
            letterSpacing = 1.6.sp,
          )
          Text(
            text = "SELECCIONAR MUNDO",
            color = CrazyOrcPalette.MutedText,
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
            letterSpacing = 1.1.sp,
          )
        }

        Column(
          modifier = Modifier
            .fillMaxWidth()
            .weight(1f)
            .padding(vertical = 4.dp),
          verticalArrangement = Arrangement.spacedBy(10.dp, Alignment.CenterVertically),
        ) {
          BiomeId.entries.forEach { biome ->
            val completed = progressState.getHighestCompleted(biome)
            val accentColor = if (biome == BiomeId.CAVES) {
              CrazyOrcPalette.CaveCrystalGlow
            } else {
              CrazyOrcPalette.ToxicCrustHighlight
            }

            Row(
              modifier = Modifier
                .fillMaxWidth()
                .clip(RoundedCornerShape(14.dp))
                .background(CrazyOrcPalette.PanelCard)
                .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(14.dp))
                .clickable { onOpenBiome(biome) }
                .padding(horizontal = 14.dp, vertical = 10.dp)
                .testTag("biome_card_${biome.name}"),
              verticalAlignment = Alignment.CenterVertically,
              horizontalArrangement = Arrangement.SpaceBetween,
            ) {
              Column(modifier = Modifier.weight(1f), verticalArrangement = Arrangement.spacedBy(3.dp)) {
                Text(
                  text = biome.displayName,
                  color = CrazyOrcPalette.GoldBright,
                  fontSize = 18.sp,
                  fontWeight = FontWeight.Black,
                )
                Text(
                  text = biome.subtitle,
                  color = CrazyOrcPalette.MutedText,
                  fontSize = 12.sp,
                  maxLines = 1,
                  overflow = TextOverflow.Ellipsis,
                )
                Text(
                  text = "Progreso: $completed / ${biome.levelCount} niveles",
                  color = accentColor,
                  fontSize = 11.sp,
                  fontWeight = FontWeight.Bold,
                )
              }

              Box(
                modifier = Modifier
                  .background(CrazyOrcPalette.ToxicAction.copy(alpha = 0.25f), RoundedCornerShape(10.dp))
                  .border(1.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(10.dp))
                  .padding(horizontal = 12.dp, vertical = 6.dp),
              ) {
                Text(
                  text = "Niveles >",
                  color = CrazyOrcPalette.ParchmentText,
                  fontSize = 12.sp,
                  fontWeight = FontWeight.ExtraBold,
                )
              }
            }
          }
        }

        Text(
          text = "Elige un mundo para ver y desbloquear sus niveles",
          color = CrazyOrcPalette.MutedText,
          fontSize = 11.sp,
        )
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
private fun MainMenuScreenPreview() {
  HolaMundoGameTheme {
    MainMenuScreen(
      progressState = PlayerProgressState(),
      onOpenAvatarSelection = {},
      onOpenBiome = {},
    )
  }
}
