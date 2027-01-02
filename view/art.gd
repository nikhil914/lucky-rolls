class_name Art
extends RefCounted
## Painted pictures from art/: one per charm, and the award medals.

const CHARM_PATH: String = "res://art/charms/%s.png"
const MEDAL_PATH: String = "res://art/awards/%s.png"
## Medal file for each award tier. Tier 0 is an award not earned yet.
const MEDALS: Array[String] = ["locked", "bronze", "silver", "gold"]


static func charm(id: String) -> Texture2D:
	return load(CHARM_PATH % id) as Texture2D


static func medal(tier: int) -> Texture2D:
	return load(MEDAL_PATH % MEDALS[clampi(tier, 0, MEDALS.size() - 1)]) as Texture2D


## A square picture for a row. Screen readers skip it, since the text beside it says the same.
static func view(tex: Texture2D, s: float) -> TextureRect:
	var r: TextureRect = TextureRect.new()
	r.texture = tex
	r.custom_minimum_size = Vector2(s, s)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
