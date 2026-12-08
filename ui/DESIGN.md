# DESIGN.md: sistema visual de Crazy Orcs

`ui/theme.tres` es la **única fuente visual de la UI**. Está asignado en Ajustes del proyecto → GUI → Theme → Custom, así que todos los `Control` lo heredan. Las escenas eligen su estilo con `theme_type_variation`; no hay `theme_override_*` en ningún `.tscn` (lo vigila `tests/unit/test_no_style_overrides.gd`).

El mundo del juego (fondos, Terreno, Obstáculos, Orcos) no usa el theme: se dibuja con `scripts/render/palette.gd`, copiada de `CrazyOrcPalette.kt`. Las dos fuentes comparten los colores de abajo.

## Escala

Kotlin medía en dp y sp. En Godot, **1 dp = 1,75 unidades** del viewport (móvil de referencia de 1080 px de alto y 420 dpi). Por eso 48 dp de zona táctil son **84 u**, el mínimo de todos los botones.

## Paleta (de `CrazyOrcPalette.kt`)

| Color | Hex | Papel en la UI |
| --- | --- | --- |
| `PANEL_DARK` | `#121016`, alfa 0,92 | Fondo de paneles (`PanelDark`, `OverlayPanel`, botón `OutlineButton`) |
| `PANEL_CARD` | `#1B1922` | Fondo de tarjetas y opciones (`WorldCard`, `LevelRow`, `ChoiceButton`) |
| `GOLD_TRIM` | `#C89B3C` | Bordes de paneles y de botones de contorno |
| `GOLD_BRIGHT` | `#EBD07A` | Títulos, texto de botones secundarios, borde de lo seleccionado, barra de carga |
| `PARCHMENT_TEXT` | `#EDE6D6` | Texto normal y de botones de acción |
| `MUTED_TEXT` | `#A8A095` | Subtítulos y textos secundarios (`MutedLabel`) |
| `TOXIC_ACTION` | `#5D8F29` | Botones de acción (`ActionButton`, `StartButton`) |
| `TOXIC_CRUST_HIGHLIGHT` | `#8FB02C` | Progreso por Mundo, barra de Avance, "toca para continuar" |
| `CRIMSON_DANGER` | `#B72424` | "GAME OVER" |
| `TOXIC_SKY_TOP/MID/HORIZON` | `#09070F` / `#171122` / `#282032` | Degradado de fondo de los menús (`ScreenBackground`) y fondo del splash |
| `ROCK_DARK` | `#1B1D22` | Pista de la barra de carga |

`Color.kt` es el esquema Material de la plantilla de Android Studio y las pantallas de Kotlin no lo usaban: no se ha portado.

## Tipografía

Fuente por defecto de Godot; la negrita es una `FontVariation` con `variation_embolden` 0,7. Tamaño base: 14 sp (25 u).

| Variación | Tamaño (sp) | Color | Uso |
| --- | --- | --- | --- |
| `TitleLabel` | 25, negrita | Dorado | "CRAZY ORCS", títulos de pantalla y de panel |
| `DangerTitleLabel` | 26, negrita | Carmesí | "GAME OVER" |
| `SectionLabel` | 13, negrita | Dorado | "GUERRERO ACTIVO", "1. MODELO DE ORCO"… |
| `CardTitle` | 16, negrita | Dorado | Nombres de Mundo, Nivel y Modelo |
| `MutedLabel` | 12 | Gris cálido | Subtítulos |
| `ProgressLabel` | 12, negrita | Verde ácido | "Progreso: n / total niveles" |
| `BadgeLabel` | 14, negrita | Dorado | "Niveles >", número de Nivel |
| `StatusLabel` | 11, negrita | Dorado | BLOQUEADO / DISPONIBLE / SUPERADO |
| `HudLabel` | 12, negrita | Dorado | "{Nivel} • META: X%" |
| `AccentLabel` | 13, negrita | Verde ácido | "Toca cualquier lugar de la pantalla para continuar" |
| `CountdownLabel` | 80, negrita y contorno | Dorado | 3-2-1 |

## Componentes

| Variación | Base | Estilo |
| --- | --- | --- |
| `ScreenBackground` | `Panel` | Degradado vertical del cielo tóxico |
| `SplashBackground` | `Panel` | `TOXIC_SKY_TOP` liso |
| `Dimmer` | `Panel` | Negro al 58 % (bajo los paneles de la Partida) |
| `ScreenMargin` | `MarginContainer` | 20 dp a los lados y 12 dp arriba y abajo; `SafeMarginContainer` le suma el área segura |
| `PanelDark` | `PanelContainer` | Borde dorado de 2 dp, esquinas de 18 dp |
| `OverlayPanel` | `PanelContainer` | Borde dorado brillante de 2 dp, esquinas de 20 dp |
| `ActionButton`, `StartButton` | `Button` | Verde de acción, borde dorado brillante, esquinas de 14 dp |
| `OutlineButton` | `Button` | Fondo de panel, borde dorado de 1,5 dp, esquinas de 10 dp |
| `ChoiceButton`, `WorldCard`, `LevelRow` | `Button` | Tarjeta; al seleccionar, borde dorado brillante |
| `TightColumn` | `VBoxContainer` | Separación de 2 u (textos dentro de tarjetas) |
| `LoadingBar` | `ProgressBar` | Pista oscura y relleno dorado, extremos redondos |
| `AdvanceBar` | `ProgressBar` | Pista de panel y relleno verde ácido |

## Zonas táctiles y área segura

- Todos los botones miden al menos **84 u** (48 dp) de alto (`tests/scenes/test_touch_and_safe_area.gd`).
- Las pantallas y el HUD van dentro de un `SafeMarginContainer`, que añade al margen del theme los bordes de `DisplayServer.get_display_safe_area()` (muescas y barras del sistema).
