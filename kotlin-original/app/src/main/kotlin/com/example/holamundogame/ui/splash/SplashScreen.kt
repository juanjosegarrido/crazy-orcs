package com.example.holamundogame.ui.splash

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.safeDrawingPadding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableFloatStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.holamundogame.R
import com.example.holamundogame.game.assets.GameResourcesCache
import com.example.holamundogame.ui.theme.CrazyOrcPalette
import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlin.math.roundToInt

/** Colores medios de los bordes superior e inferior del logo, para rellenar el espacio sobrante. */
private val SplashBackgroundTop = Color(0xFF0A0C11)
private val SplashBackgroundBottom = Color(0xFF060709)
private val SplashBackground = Brush.verticalGradient(listOf(SplashBackgroundTop, SplashBackgroundBottom))

/** Tiempo mínimo visible del logo de estudio mientras cargan los recursos. */
private const val MIN_SPLASH_MILLIS = 2_800L

/**
 * Pantalla de carga real (Splash Screen).
 * Muestra el logo de "Crazy Orcs SOFTWARE" (CO + orco) en formato horizontal mientras
 * precarga texturas, personajes y niveles en memoria. Al terminar, pasa al Menú Principal.
 */
@Composable
fun SplashScreen(onFinished: () -> Unit) {
  val context = LocalContext.current
  val currentOnFinished by rememberUpdatedState(onFinished)

  var loadProgress by remember { mutableFloatStateOf(0f) }
  var statusText by remember { mutableStateOf("Iniciando motor del juego...") }

  LaunchedEffect(Unit) {
    coroutineScope {
      val minimumTime = async { delay(MIN_SPLASH_MILLIS) }
      val loading = async {
        GameResourcesCache.preloadAll(context.applicationContext) { progress, status ->
          loadProgress = progress
          statusText = status
        }
      }
      loading.await()
      minimumTime.await()
    }
    currentOnFinished()
  }

  Box(
    modifier = Modifier
      .fillMaxSize()
      .background(SplashBackground)
      .safeDrawingPadding()
      .padding(horizontal = 24.dp, vertical = 12.dp),
  ) {
    // Logo centrado y proporcionado en horizontal sin deformación
    Image(
      painter = painterResource(R.drawable.co_vert),
      contentDescription = "Logo Crazy Orcs Software",
      modifier = Modifier
        .fillMaxSize()
        .padding(bottom = 52.dp),
      contentScale = ContentScale.Fit,
      alignment = Alignment.Center,
    )

    // Barra de carga real superpuesta limpiamente en la zona inferior
    Column(
      modifier = Modifier
        .align(Alignment.BottomCenter)
        .fillMaxWidth(0.55f)
        .background(CrazyOrcPalette.PanelDark, RoundedCornerShape(12.dp))
        .border(1.dp, CrazyOrcPalette.GoldTrim.copy(alpha = 0.7f), RoundedCornerShape(12.dp))
        .padding(horizontal = 16.dp, vertical = 8.dp),
      horizontalAlignment = Alignment.CenterHorizontally,
      verticalArrangement = Arrangement.Center,
    ) {
      val percent = (loadProgress * 100f).roundToInt()
      Text(
        text = "$statusText ($percent%)",
        color = CrazyOrcPalette.ParchmentText,
        fontSize = 12.sp,
        fontWeight = FontWeight.SemiBold,
      )
      Spacer(modifier = Modifier.height(6.dp))
      LinearProgressIndicator(
        progress = { loadProgress },
        modifier = Modifier
          .fillMaxWidth()
          .height(7.dp)
          .clip(RoundedCornerShape(50)),
        color = CrazyOrcPalette.GoldBright,
        trackColor = CrazyOrcPalette.RockDark,
      )
    }
  }
}
