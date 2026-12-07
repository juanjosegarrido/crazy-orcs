package com.example.holamundogame.data

import android.content.Context
import android.content.SharedPreferences
import com.example.holamundogame.game.model.BiomeId
import com.example.holamundogame.game.model.LevelId
import com.example.holamundogame.game.model.OrcAvatar
import com.example.holamundogame.game.model.OrcModel
import com.example.holamundogame.game.model.OrcSkinColor
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * Abstracción de almacenamiento clave-valor para desacoplar la lógica de progresión
 * de Android SharedPreferences en pruebas unitarias.
 */
interface ProgressStorage {
  fun getInt(key: String, defaultValue: Int): Int
  fun putInt(key: String, value: Int)
  fun getString(key: String, defaultValue: String): String
  fun putString(key: String, value: String)
}

class SharedPreferencesProgressStorage(
  context: Context,
  prefsName: String = "crazy_orcs_progress",
) : ProgressStorage {
  private val prefs: SharedPreferences =
    context.applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)

  override fun getInt(key: String, defaultValue: Int): Int = prefs.getInt(key, defaultValue)

  override fun putInt(key: String, value: Int) {
    prefs.edit().putInt(key, value).commit()
  }

  override fun getString(key: String, defaultValue: String): String =
    prefs.getString(key, defaultValue) ?: defaultValue

  override fun putString(key: String, value: String) {
    prefs.edit().putString(key, value).commit()
  }
}

class InMemoryProgressStorage : ProgressStorage {
  private val ints = mutableMapOf<String, Int>()
  private val strings = mutableMapOf<String, String>()

  override fun getInt(key: String, defaultValue: Int): Int = ints[key] ?: defaultValue

  override fun putInt(key: String, value: Int) {
    ints[key] = value
  }

  override fun getString(key: String, defaultValue: String): String = strings[key] ?: defaultValue

  override fun putString(key: String, value: String) {
    strings[key] = value
  }
}

/**
 * Instantánea observable del progreso y personalización del jugador.
 */
data class PlayerProgressState(
  val selectedAvatar: OrcAvatar = OrcAvatar(),
  val skinsByModel: Map<OrcModel, OrcSkinColor> = emptyMap(),
  val highestCompletedByBiome: Map<BiomeId, Int> = emptyMap(),
) {
  fun getHighestCompleted(biome: BiomeId): Int =
    (highestCompletedByBiome[biome] ?: 0).coerceIn(0, biome.levelCount)

  fun isLevelUnlocked(levelId: LevelId): Boolean =
    levelId.levelNumber <= getHighestCompleted(levelId.biome) + 1

  fun isLevelCompleted(levelId: LevelId): Boolean =
    levelId.levelNumber <= getHighestCompleted(levelId.biome)

  /**
   * Preselección inteligente: devuelve el nivel más alto alcanzado y superado
   * dentro de [biome], o el Nivel 1 si todavía no se ha superado ninguno.
   */
  fun getSmartPreselectedLevel(biome: BiomeId): LevelId {
    val highestCompleted = getHighestCompleted(biome)
    val targetNumber = highestCompleted.coerceIn(1, biome.levelCount)
    return LevelId.forBiome(biome).firstOrNull { it.levelNumber == targetNumber }
      ?: LevelId.forBiome(biome).first()
  }
}

/**
 * Repositorio persistente de desbloqueo de niveles por bioma y personalización del avatar orco.
 */
class GameProgressRepository(
  private val storage: ProgressStorage,
) {
  private val _state = MutableStateFlow(loadFromStorage())
  val state: StateFlow<PlayerProgressState> = _state.asStateFlow()

  private fun loadFromStorage(): PlayerProgressState {
    val activeModel = runCatching {
      OrcModel.valueOf(storage.getString(KEY_ACTIVE_MODEL, OrcModel.WARLORD.name))
    }.getOrDefault(OrcModel.WARLORD)

    val skinsByModel = OrcModel.entries.associateWith { model ->
      val storedSkin = storage.getString(skinKey(model), model.defaultSkin.name)
      runCatching { OrcSkinColor.valueOf(storedSkin) }.getOrDefault(model.defaultSkin)
    }

    val highestByBiome = BiomeId.entries.associateWith { biome ->
      storage.getInt(completedKey(biome), 0).coerceIn(0, biome.levelCount)
    }

    val activeSkin = skinsByModel[activeModel] ?: activeModel.defaultSkin
    return PlayerProgressState(
      selectedAvatar = OrcAvatar(model = activeModel, skinColor = activeSkin),
      skinsByModel = skinsByModel,
      highestCompletedByBiome = highestByBiome,
    )
  }

  fun selectModel(model: OrcModel) {
    storage.putString(KEY_ACTIVE_MODEL, model.name)
    _state.value = loadFromStorage()
  }

  fun setSkinColorForModel(model: OrcModel, skinColor: OrcSkinColor) {
    storage.putString(KEY_ACTIVE_MODEL, model.name)
    storage.putString(skinKey(model), skinColor.name)
    _state.value = loadFromStorage()
  }

  fun markLevelCompleted(levelId: LevelId) {
    val currentHighest = _state.value.getHighestCompleted(levelId.biome)
    if (levelId.levelNumber > currentHighest) {
      storage.putInt(completedKey(levelId.biome), levelId.levelNumber.coerceAtMost(levelId.biome.levelCount))
      _state.value = loadFromStorage()
    }
  }

  fun getDefaultSelectedLevel(biome: BiomeId): LevelId =
    _state.value.getSmartPreselectedLevel(biome)

  fun isLevelUnlocked(levelId: LevelId): Boolean =
    _state.value.isLevelUnlocked(levelId)

  companion object {
    private const val KEY_ACTIVE_MODEL = "active_orc_model"
    private fun skinKey(model: OrcModel) = "orc_skin_${model.name}"
    private fun completedKey(biome: BiomeId) = "highest_completed_${biome.name}"
  }
}
