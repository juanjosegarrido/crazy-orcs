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
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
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
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.OrcSkinColor
import com.example.holamundogame.ui.game.drawFierceOrc
import com.example.holamundogame.ui.game.drawOrcHeadIcon
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import com.example.holamundogame.ui.theme.HolaMundoGameTheme

/**
 * Pantalla dedicada de Selección y Personalización de Avatar en formato horizontal.
 * Incluye botón obligatorio "Atrás", selector de modelos base de orco y, justo debajo
 * del modelo activo, personalización del color de piel específico de ese orco.
 */
@Composable
fun AvatarSelectionScreen(
  progressState: PlayerProgressState,
  onSelectModel: (OrcModel) -> Unit,
  onSelectSkinForModel: (OrcModel, OrcSkinColor) -> Unit,
  onBack: () -> Unit,
  modifier: Modifier = Modifier,
) {
  val activeAvatar = progressState.selectedAvatar
  val activeModel = activeAvatar.model
  val activeSkin = activeAvatar.skinColor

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
    Column(
      modifier = Modifier
        .fillMaxSize()
        .safeDrawingPadding()
        .padding(horizontal = 24.dp, vertical = 14.dp),
      verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
      // Cabecera con botón obligatorio "Atrás"
      Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically,
        horizontalArrangement = Arrangement.SpaceBetween,
      ) {
        OutlinedButton(
          onClick = onBack,
          modifier = Modifier.testTag("avatar_back_button"),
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

        Text(
          text = "SELECCIÓN DE AVATAR",
          color = CrazyOrcPalette.GoldBright,
          fontSize = 20.sp,
          fontWeight = FontWeight.Black,
          letterSpacing = 1.4.sp,
        )

        Spacer(modifier = Modifier.width(84.dp))
      }

      Row(
        modifier = Modifier
          .fillMaxWidth()
          .weight(1f),
        horizontalArrangement = Arrangement.spacedBy(18.dp),
      ) {
        // Panel izquierdo: vista previa en grande del modelo activo y su piel personalizada
        Column(
          modifier = Modifier
            .weight(0.75f)
            .fillMaxHeight()
            .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(18.dp))
            .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(18.dp))
            .padding(16.dp),
          horizontalAlignment = Alignment.CenterHorizontally,
          verticalArrangement = Arrangement.Center,
        ) {
          Box(
            modifier = Modifier
              .size(132.dp)
              .background(CrazyOrcPalette.PanelCard, RoundedCornerShape(18.dp))
              .border(2.dp, Color(activeSkin.skinHighlightHex), RoundedCornerShape(18.dp))
              .padding(14.dp),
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

          Spacer(modifier = Modifier.height(10.dp))

          Text(
            text = activeModel.displayName,
            color = CrazyOrcPalette.ParchmentText,
            fontSize = 22.sp,
            fontWeight = FontWeight.Black,
          )
          Text(
            text = activeModel.roleTitle,
            color = CrazyOrcPalette.GoldBright,
            fontSize = 13.sp,
            fontWeight = FontWeight.Bold,
          )
          Spacer(modifier = Modifier.height(4.dp))
          Text(
            text = "Piel: ${activeSkin.displayName}",
            color = Color(activeSkin.skinHighlightHex),
            fontSize = 12.sp,
            fontWeight = FontWeight.Bold,
          )
          Spacer(modifier = Modifier.height(4.dp))
          Text(
            text = activeModel.description,
            color = CrazyOrcPalette.MutedText,
            fontSize = 11.sp,
            maxLines = 2,
            overflow = TextOverflow.Ellipsis,
          )
        }

        // Panel derecho: Primero selector de modelo base y justo debajo personalización de piel
        Column(
          modifier = Modifier
            .weight(1.25f)
            .fillMaxHeight()
            .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(18.dp))
            .border(1.5.dp, CrazyOrcPalette.GoldTrim, RoundedCornerShape(18.dp))
            .padding(14.dp),
          verticalArrangement = Arrangement.SpaceBetween,
        ) {
          Column(verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Text(
              text = "1. MODELO DE ORCO",
              color = CrazyOrcPalette.GoldBright,
              fontSize = 12.sp,
              fontWeight = FontWeight.ExtraBold,
              letterSpacing = 1.sp,
            )

            Row(
              modifier = Modifier.fillMaxWidth(),
              horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
              OrcModel.entries.forEach { model ->
                val isSelected = model == activeModel
                val modelSkin = progressState.skinsByModel[model] ?: model.defaultSkin
                Column(
                  modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(14.dp))
                    .background(
                      if (isSelected) CrazyOrcPalette.PanelCard else CrazyOrcPalette.ToxicSkyTop.copy(alpha = 0.7f),
                    )
                    .border(
                      width = if (isSelected) 2.dp else 1.dp,
                      color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.RockMid,
                      shape = RoundedCornerShape(14.dp),
                    )
                    .clickable { onSelectModel(model) }
                    .padding(vertical = 7.dp, horizontal = 4.dp)
                    .testTag("orc_model_${model.name}"),
                  horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                  Canvas(modifier = Modifier.size(30.dp)) {
                    drawOrcHeadIcon(
                      avatar = OrcAvatar(model = model, skinColor = modelSkin),
                      left = 0f,
                      top = 0f,
                      sizePx = size.minDimension,
                    )
                  }
                  Spacer(modifier = Modifier.height(4.dp))
                  Text(
                    text = model.displayName,
                    color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.ParchmentText,
                    fontSize = 12.sp,
                    fontWeight = FontWeight.ExtraBold,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                  )
                  Text(
                    text = model.roleTitle,
                    color = CrazyOrcPalette.MutedText,
                    fontSize = 10.sp,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                  )
                }
              }
            }
          }

          // Justo debajo del modelo activo: opción para personalizar su color de piel
          Column(
            modifier = Modifier
              .fillMaxWidth()
              .background(CrazyOrcPalette.PanelCard.copy(alpha = 0.7f), RoundedCornerShape(14.dp))
              .border(1.dp, CrazyOrcPalette.RockMid, RoundedCornerShape(14.dp))
              .padding(10.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp),
          ) {
            Text(
              text = "2. COLOR DE PIEL DE ${activeModel.displayName.uppercase()}",
              color = CrazyOrcPalette.GoldBright,
              fontSize = 12.sp,
              fontWeight = FontWeight.ExtraBold,
              letterSpacing = 0.8.sp,
            )

            Row(
              modifier = Modifier.fillMaxWidth(),
              horizontalArrangement = Arrangement.spacedBy(6.dp),
            ) {
              OrcSkinColor.entries.forEach { skin ->
                val isSelected = skin == activeSkin
                Column(
                  modifier = Modifier
                    .weight(1f)
                    .clip(RoundedCornerShape(10.dp))
                    .background(
                      if (isSelected) CrazyOrcPalette.ToxicSkyMid else Color.Transparent,
                    )
                    .border(
                      width = if (isSelected) 2.dp else 1.dp,
                      color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.RockMid,
                      shape = RoundedCornerShape(10.dp),
                    )
                    .clickable { onSelectSkinForModel(activeModel, skin) }
                    .padding(vertical = 6.dp, horizontal = 3.dp)
                    .testTag("orc_skin_${skin.name}"),
                  horizontalAlignment = Alignment.CenterHorizontally,
                ) {
                  Box(
                    modifier = Modifier
                      .size(22.dp)
                      .clip(CircleShape)
                      .background(
                        Brush.radialGradient(
                          colors = listOf(Color(skin.skinHighlightHex), Color(skin.skinHex), Color(skin.skinShadowHex)),
                        ),
                      )
                      .border(
                        width = if (isSelected) 2.dp else 1.dp,
                        color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.OrcOutline,
                        shape = CircleShape,
                      ),
                  )
                  Spacer(modifier = Modifier.height(4.dp))
                  Text(
                    text = skin.displayName,
                    color = if (isSelected) CrazyOrcPalette.GoldBright else CrazyOrcPalette.ParchmentText,
                    fontSize = 9.sp,
                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis,
                  )
                }
              }
            }
          }
        }
      }
    }
  }
}

@Preview(showBackground = true, widthDp = 840, heightDp = 390)
@Composable
private fun AvatarSelectionScreenPreview() {
  HolaMundoGameTheme {
    AvatarSelectionScreen(
      progressState = PlayerProgressState(),
      onSelectModel = {},
      onSelectSkinForModel = { _, _ -> },
      onBack = {},
    )
  }
}
