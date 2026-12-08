class_name OrcPainter
extends RefCounted
## Dibujo del Orco, portado de drawFierceOrc y drawOrcHeadIcon (GameRenderer.kt). Espacio de vista.


## Colores de un Avatar: los de la Piel y el Modelo, más los fijos del equipo (CrazyOrcPalette).
static func colors(model: OrcModelData, skin: SkinData) -> Dictionary:
	return {
		"skin": skin.base, "shadow": skin.shadow, "highlight": skin.highlight,
		"war_paint": model.war_paint, "eye": model.eye,
		"outline": Palette.ORC_OUTLINE, "leather": Palette.ORC_LEATHER, "leather_light": Palette.ORC_LEATHER_LIGHT,
		"iron": Palette.ORC_IRON, "tusk": Palette.ORC_TUSK, "sclera": Palette.ORC_EYE_SCLERA, "scar": Palette.ORC_SCAR,
	}
