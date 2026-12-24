extends GutTest

var _saved: Dictionary


func before_each() -> void:
	_saved = Save.data.duplicate(true)
	Save.data = {"version": 1, "stars": {}, "sound": false, "haptics": false, "tip_step": 3}


func after_each() -> void:
	Save.data = _saved


func _stage() -> DiceStage3D:
	var s: DiceStage3D = DiceStage3D.new()
	s.size = Vector2(1000, 700)
	add_child_autofree(s)
	s.size = Vector2(1000, 700)
	await wait_physics_frames(3)
	return s


func test_die_mesh_has_normals_colours_and_stays_small() -> void:
	var m: ArrayMesh = MeshKit.die(PackedInt32Array([1, 2, 3, 4, 5, 6]), Look.IVORY, Look.PIP, Look.CHIPS)
	var arrays: Array = m.surface_get_arrays(0)
	var verts: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	assert_eq((arrays[Mesh.ARRAY_NORMAL] as PackedVector3Array).size(), verts)
	assert_eq((arrays[Mesh.ARRAY_COLOR] as PackedColorArray).size(), verts)
	assert_lt(verts / 3, 4000, "triangles per die")
	assert_same(m, MeshKit.die(PackedInt32Array([1, 2, 3, 4, 5, 6]), Look.IVORY, Look.PIP, Look.CHIPS), "cached")


func test_every_face_lands_up_on_its_slot() -> void:
	for slot: int in 6:
		var up: Vector3 = MeshKit.face_up(slot, 0.3) * MeshKit.SLOT_NORMALS[slot]
		assert_almost_eq(up.y, 1.0, 0.001, "slot %d" % slot)
	var starred: PackedInt32Array = [Scorer.STAR, 2, 3, 4, 5, 6]
	assert_eq(MeshKit.slot_of(starred, Scorer.STAR), 0)
	assert_eq(MeshKit.slot_of(PackedInt32Array([1, 2, 3, 4, 5, 6]), 6), 5)
	for f: int in range(1, 7):
		var opposite: int = 7 - f
		var a: Vector3 = MeshKit.SLOT_NORMALS[f - 1]
		var b: Vector3 = MeshKit.SLOT_NORMALS[opposite - 1]
		assert_almost_eq(a.dot(b), -1.0, 0.001, "%d faces %d" % [f, opposite])


func test_dice_sit_in_order_inside_the_board_and_never_overlap() -> void:
	var s: DiceStage3D = await _stage()
	for i: int in 5:
		s.show_face(i, i + 1, i % 2 == 0, false)
	s.finish_motion()
	var area: Rect2 = Rect2(Vector2.ZERO, s.size)
	var prev: float = -INF
	for i: int in 5:
		var r: Rect2 = s.die_rect(i)
		assert_true(area.encloses(r), "die %d inside" % i)
		assert_gt(r.get_center().x, prev, "left to right")
		prev = r.get_center().x
		assert_eq(s.die_at(r.get_center()), i, "tap round trip")
		for j: int in range(i + 1, 5):
			assert_false(r.intersects(s.die_rect(j)), "%d and %d" % [i, j])


func test_held_dice_never_hide_the_top_of_another_die() -> void:
	var s: DiceStage3D = await _stage()
	for i: int in 5:
		s.show_face(i, 6, i % 2 == 1, false)
	s.finish_motion()
	for i: int in 5:
		var d: Dictionary = s._dice[i]
		var top: Vector2 = s.world_to_local((d["pos"] as Vector3) + Vector3(0, 0.5, 0))
		for j: int in 5:
			if j != i:
				assert_false(s.die_rect(j).has_point(top), "die %d over the top of %d" % [j, i])


func test_rolled_dice_land_on_the_faces_the_rules_chose() -> void:
	var s: DiceStage3D = await _stage()
	var faces: Array[int] = [3, 6, 1, 5, Scorer.STAR]
	s.set_die_faces(4, PackedInt32Array([Scorer.STAR, 2, 3, 4, 5, 6]))
	for i: int in 5:
		s.show_face(i, faces[i], false, false, true, 0.0)
	assert_true(s.is_busy())
	s.finish_motion()
	for i: int in 5:
		var d: Dictionary = s._dice[i]
		var slot: int = MeshKit.slot_of(d["faces"], faces[i])
		var up: Vector3 = (d["rot"] as Quaternion) * MeshKit.SLOT_NORMALS[slot]
		assert_almost_eq(up.y, 1.0, 0.001, "die %d shows %d" % [i, faces[i]])
	assert_false(s.is_busy())


func test_table_stays_within_node_and_material_budget() -> void:
	var s: DiceStage3D = await _stage()
	var def: RunDef = load("res://data/run.tres")
	var charms: Array[CharmDef] = []
	for k: int in 5:
		charms.append(def.charms[k])
	s.set_charms(charms)
	s.hand_scored(9999, Scorer.Rank.FIVE, true)
	await wait_physics_frames(2)
	assert_lte(s.mesh_node_count(), 50)
	assert_lte(s.material_count(), 8)


func test_reduce_motion_turns_off_stops_shake_and_shower() -> void:
	Save.data["reduce_motion"] = true
	var s: DiceStage3D = await _stage()
	s.hand_scored(9999, Scorer.Rank.FIVE, true)
	await wait_physics_frames(2)
	assert_false(s.clock.is_stopped())
	assert_eq(s.shake.amount(), 0.0)
	assert_eq(s._chips.multimesh.visible_instance_count, 0)
	s.show_face(0, 4, false, false, true)
	assert_false(s.is_tumbling(0), "no tumble with reduce motion")


func test_switching_to_simple_board_and_back_keeps_the_run() -> void:
	var def: RunDef = load("res://data/run.tres")
	var run: RunState = RunState.new(def, 4242)
	run.toggle_hold(1)
	run.reroll()
	var before: Dictionary = RunSnapshot.to_dict(run)
	var view: LuckyView = LuckyView.new()
	view.setup(run, Look.MULT)
	add_child_autofree(view)
	await wait_physics_frames(2)
	assert_true(view.board() is DiceStage3D)
	Save.data["graphics"] = "simple"
	view.rebuild_board()
	assert_true(view.board() is DiceStage2D)
	Save.data["graphics"] = "auto"
	view.rebuild_board()
	assert_true(view.board() is DiceStage3D)
	assert_eq(RunSnapshot.to_dict(view.run), before)
	# Lets the tiles and panels of the two rebuilds be freed before the orphan count.
	await wait_physics_frames(2)


func test_held_dice_stay_put_while_the_rest_roll() -> void:
	var s: DiceStage3D = await _stage()
	for i: int in 5:
		s.show_face(i, 4, i < 2, false)
	s.finish_motion()
	var before: Vector3 = s._dice[0]["pos"]
	for i: int in 5:
		s.show_face(i, 4 if i < 2 else 2, i < 2, false, i >= 2, 0.0)
	await wait_physics_frames(4)
	assert_eq(s._dice[0]["pos"], before, "held die does not move")
	assert_false(s.is_tumbling(0))
	assert_true(s.is_tumbling(3))
	assert_gt((s._dice[0]["pos"] as Vector3).y, (s._rest(3, false) as Vector3).y, "held dice sit higher")


func test_effects_come_from_fixed_pools() -> void:
	var s: DiceStage3D = await _stage()
	var nodes: int = s.find_children("*", "", true, false).size()
	for round_no: int in 6:
		for i: int in 5:
			s.show_face(i, 1 + round_no, false, true, true, 0.0)
		s.finish_motion()
		for i: int in 5:
			s._puff(Vector3.ZERO)
		s.score_started([0, 1, 2, 3, 4] as Array[int])
		s.bump(0, "+6")
		s.hand_scored(900, Scorer.Rank.FIVE, true)
		await wait_physics_frames(2)
	assert_eq(s.find_children("*", "", true, false).size(), nodes, "no nodes made while playing")
	assert_lte(s._chips.multimesh.visible_instance_count, DiceStage3D.CHIPS)


func test_lower_quality_means_fewer_effects() -> void:
	var s: DiceStage3D = await _stage()
	var last: int = 1000
	for level: String in ["high", "balanced", "saver"]:
		s.apply_quality(level)
		s._chips.multimesh.visible_instance_count = 0
		s.hand_scored(900, Scorer.Rank.PAIR, true)
		var shown: int = s._chips.multimesh.visible_instance_count
		assert_lt(shown, last, level)
		assert_gt(shown, 0, level)
		last = shown
	s._chips.multimesh.visible_instance_count = 0
	s.hand_scored(900, Scorer.Rank.FIVE, false)
	assert_eq(s._chips.multimesh.visible_instance_count, 0, "saver keeps sparks for a cleared table")


func test_reduce_motion_keeps_every_cue_on_screen() -> void:
	Save.data["reduce_motion"] = true
	var def: RunDef = load("res://data/run.tres")
	var run: RunState = RunState.new(def, 4242)
	run.charms.append(def.charms[0])
	for i: int in 5:
		run.faces[i] = 6
	var view: LuckyView = LuckyView.new()
	view.setup(run, Look.MULT)
	add_child_autofree(view)
	await wait_physics_frames(2)
	var s: DiceStage3D = view.board() as DiceStage3D
	s.show_face(0, 6, true, true)
	assert_eq(float(s._dice[0]["lit"]), 1.0, "hold ring is up at once")
	view._on_play()
	await wait_physics_frames(3)
	assert_true(view._busy, "the score waits to be read")
	for i: int in 5:
		assert_true(bool(s._dice[i]["counting"]), "die %d is marked" % i)
		assert_eq(float(s._dice[i]["hop"]), -1.0, "die %d does not hop" % i)
	assert_true(view._tiles[0].fired, "the charm stays lit")
	assert_true(view._meter.is_met(), "the meter shows the target is met")
	assert_ne(view._total_l.text, "…")
	assert_eq(s.shake.amount(), 0.0)
	assert_eq(s._chips.multimesh.visible_instance_count, 0)


func test_cleared_banner_keeps_words_whole() -> void:
	Save.data["reduce_motion"] = true
	var def: RunDef = load("res://data/run.tres")
	var view: LuckyView = LuckyView.new()
	view.setup(RunState.new(def, 1), Look.MULT)
	view.size = Vector2(1000, 1600)
	add_child_autofree(view)
	await wait_physics_frames(2)
	view._show_cleared_banner()
	await wait_physics_frames(2)
	var plate: Control = view._banner.get_child(0)
	assert_gt(plate.size.x, plate.size.y, "wider than tall")


func test_flat_board_marks_the_counted_dice_too() -> void:
	Save.data["reduce_motion"] = true
	var s: DiceStage2D = DiceStage2D.new()
	add_child_autofree(s)
	s.score_started([1, 3] as Array[int])
	assert_true(s._dice[1].counting)
	assert_false(s._dice[0].counting)
	s.show_face(1, 2, false, false)
	assert_false(s._dice[1].counting, "cleared for the next hand")
