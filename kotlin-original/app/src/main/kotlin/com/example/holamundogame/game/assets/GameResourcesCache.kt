package com.example.holamundogame.game.assets

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import com.example.holamundogame.R
import com.example.holamundogame.game.level.LevelGenerator
import com.example.holamundogame.game.model.GameConfig
import com.example.holamundogame.game.model.LevelDefinition
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcModel
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.withContext

/**
 * Caché en memoria de recursos precargados durante la pantalla de carga (Splash).
 * Almacena texturas decodificadas, modelos de personajes y todos los niveles por bioma.
 */
object GameResourcesCache {
  @Volatile
  var logoBitmap: Bitmap? = null
    private set

  @Volatile
  var cachedLevels: Map<LevelId, LevelDefinition> = emptyMap()
    private set

  @Volatile
  private var cachedConfig: GameConfig? = null

  @Volatile
  var cachedOrcModels: List<OrcModel> = emptyList()
    private set

  @Volatile
  var isLoaded: Boolean = false
    private set

  /**
   * Carga secuencialmente en memoria las texturas, avatares y los 5 niveles,
   * reportando progreso [0f..1f] y estado legible a la pantalla de carga.
   */
  suspend fun preloadAll(
    context: Context,
    config: GameConfig = GameConfig(),
    onProgress: (progress: Float, statusText: String) -> Unit,
  ) = withContext(Dispatchers.IO) {
    if (isLoaded && cachedConfig == config) {
      onProgress(1f, "¡Listo!")
      return@withContext
    }

    onProgress(0.15f, "Cargando texturas e identidad visual...")
    if (logoBitmap == null) {
      logoBitmap = BitmapFactory.decodeResource(context.resources, R.drawable.co_vert)
    }
    delay(420L)

    onProgress(0.40f, "Preparando modelos de orcos y armaduras...")
    cachedOrcModels = OrcModel.entries.toList()
    delay(420L)

    onProgress(0.68f, "Generando niveles de Tierras Tóxicas...")
    val builtLevels = LinkedHashMap<LevelId, LevelDefinition>()
    LevelId.entries.filter { !it.isCaveBiome }.forEach { levelId ->
      builtLevels[levelId] = LevelGenerator.createLevel(levelId, config)
    }
    delay(420L)

    onProgress(0.92f, "Construyendo galerías de las Cuevas...")
    LevelId.entries.filter { it.isCaveBiome }.forEach { levelId ->
      builtLevels[levelId] = LevelGenerator.createLevel(levelId, config)
    }
    cachedLevels = builtLevels
    cachedConfig = config
    delay(420L)

    isLoaded = true
    onProgress(1f, "¡Recursos cargados!")
  }

  fun getLevelOrGenerate(levelId: LevelId, config: GameConfig): LevelDefinition {
    val cached = cachedLevels[levelId]
    if (cached != null && cachedConfig == config) {
      return cached
    }
    return LevelGenerator.createLevel(levelId, config)
  }
}
