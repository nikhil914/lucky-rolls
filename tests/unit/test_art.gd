extends GutTest
## Every picture the views ask for exists, is square and has a transparent background.


func _check(tex: Texture2D, side: int, label: String) -> void:
	assert_not_null(tex, label)
	if tex == null:
		return
	assert_eq(tex.get_size(), Vector2(side, side), label)
	var img: Image = tex.get_image()
	assert_true(img.has_mipmaps(), "%s has mipmaps" % label)
	for at: Vector2i in [Vector2i(0, 0), Vector2i(side - 1, 0), Vector2i(0, side - 1), Vector2i(side - 1, side - 1)]:
		assert_eq(img.get_pixelv(at).a, 0.0, "%s corner %s" % [label, at])


func test_every_charm_has_a_picture() -> void:
	var def: RunDef = load("res://data/run.tres")
	for c: CharmDef in def.charms:
		_check(Art.charm(c.id), 256, c.id)


func test_every_award_tier_has_a_medal() -> void:
	assert_eq(Art.MEDALS.size(), Str.TIERS.size())
	for t: int in Art.MEDALS.size():
		_check(Art.medal(t), 128, Art.MEDALS[t])
