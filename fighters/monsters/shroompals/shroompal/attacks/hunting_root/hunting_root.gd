extends ShroomAttack
## Котогриб выглядывает из стены и выбирает цель. Корень сначала
## показывает путь пунктиром, затем прорастает и рассыпает споры.

func get_duration() -> float:
	return 13.5

func run() -> void:
	var r := box_rect()
	await wait(0.4)
	for wave in 5:
		var horizontal := wave % 2 == 0
		var positive := wave % 4 < 2
		var target := soul_pos().clamp(soul_area().position, soul_area().end)
		var origin: Vector2
		var end: Vector2
		if horizontal:
			origin = Vector2(r.position.x if positive else r.end.x, clampf(target.y + (30.0 if wave % 3 == 0 else -30.0), r.position.y + 15.0, r.end.y - 15.0))
			end = Vector2(r.end.x if positive else r.position.x, clampf(2.0 * target.y - origin.y, r.position.y + 8.0, r.end.y - 8.0))
		else:
			origin = Vector2(clampf(target.x + (30.0 if wave % 3 == 0 else -30.0), r.position.x + 15.0, r.end.x - 15.0), r.position.y if positive else r.end.y)
			end = Vector2(clampf(2.0 * target.x - origin.x, r.position.x + 8.0, r.end.x - 8.0), r.end.y if positive else r.position.y)
		var cat := Sprite2D.new()
		cat.texture = TEX_MINI_CAT
		cat.hframes = 2
		cat.position = origin
		cat.flip_h = not positive
		over.add_child(cat)
		cat.scale = Vector2(0.6, 0.6)
		cat.create_tween().tween_property(cat, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
		var roots: Array[RootStrand] = []
		roots.append(_strand(origin, end))
		if wave >= 3:
			var offset := Vector2(0, 34.0 if target.y < r.get_center().y else -34.0) if horizontal else Vector2(34.0 if target.x < r.get_center().x else -34.0, 0)
			roots.append(_strand((origin + offset).clamp(r.position, r.end), (end + offset).clamp(r.position, r.end)))
		sfx("snd_shroom", 0.32)
		await wait(0.85)
		cat.frame = 1
		cat.scale = Vector2(1.2, 0.8)
		cat.create_tween().tween_property(cat, "scale", Vector2.ONE, 0.2)
		for root in roots:
			root.grow()
			puff(root.points[0], COL_SPOT_LIGHT, 6, 30.0)
		sfx("snd_impact", 0.3)
		await wait(0.75)
		for root in roots:
			if is_instance_valid(root):
				root.withered.connect(_release_spores)
				root.wither()
		cat.create_tween().tween_property(cat, "modulate:a", 0.0, 0.3)
		await wait(0.4)
		cat.queue_free()

func _strand(from: Vector2, to: Vector2) -> RootStrand:
	var root := RootStrand.new()
	root.grow_speed = 70.0 * pace()
	root.setup(RootStrand.make_path(from, to, 4.0))
	field.add_child(root)
	return root

func _release_spores(buds: PackedVector2Array) -> void:
	for i in range(1, buds.size(), 2):
		var dir := (buds[i] - box_rect().get_center()).normalized()
		if dir == Vector2.ZERO:
			dir = Vector2.UP
		var p := spore(buds[i], dir * 24.0 * pace())
		p.drag = 0.2
		p.life = 2.0
		p.graze_points = 3
