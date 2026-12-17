extends ShroomAttack
## Из подсвеченных участков пола и потолка вырастают грибы на ножках,
## задерживаются и выпускают веер спор. Между ними остается проход.
const PLANS: Array = [[0, 2, 4], [1, 3], [0, 2, 4], [1, 3]]

func get_duration() -> float:
	return 13.0

func run() -> void:
	var r := box_rect()
	await wait(0.4)
	for wave in 4:
		var floor_side := wave % 2 == 0
		var edge := r.end.y if floor_side else r.position.y
		var dy := -1.0 if floor_side else 1.0
		var stems: Array[StalkShroom] = []
		var warnings: Array[ColorRect] = []
		var caps: Array[Sprite2D] = []
		for col in PLANS[wave]:
			var x := r.position.x + (float(col) + 0.5) * r.size.x / 5.0
			var warn := ColorRect.new()
			warn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			warn.position = Vector2(x - 8.0, edge - 54.0 if floor_side else edge)
			warn.size = Vector2(16.0, 54.0)
			warn.color = Color(COL_SPOT, 0.0)
			field.add_child(warn)
			field.move_child(warn, 0)
			var wt := warn.create_tween()
			wt.tween_property(warn, "color:a", 0.2, 0.35)
			wt.tween_property(warn, "color:a", 0.07, 0.35)
			warnings.append(warn)
			var cap := Sprite2D.new()
			cap.texture = TEX_CAP_TOP
			cap.position = Vector2(x, edge + dy * 3.0)
			cap.flip_v = not floor_side
			field.add_child(cap)
			caps.append(cap)
			var stem := StalkShroom.new()
			stem.position = Vector2(x, edge)
			if not floor_side:
				stem.scale.y = -1.0
			field.add_child(stem)
			stems.append(stem)
		sfx("snd_shroom", 0.3)
		await wait(0.8)
		for cap in caps:
			cap.queue_free()
		for stem in stems:
			puff(stem.position, COL_SPOT, 8, 35.0)
			stem.create_tween().tween_property(stem, "height", 44.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		sfx("snd_impact", 0.35)
		await wait(0.55)
		for stem in stems:
			var tip := stem.position + Vector2(0, dy * 49.0)
			puff(tip, COL_SPOT_LIGHT, 7, 30.0)
			for angle in [-0.45, 0.0, 0.45]:
				var dir := Vector2(0, dy).rotated(angle)
				var p := spore(tip + dir * 4.0, dir * 43.0 * pace())
				p.graze_points = 3
		sfx("snd_shroom", 0.4)
		await wait(0.35)
		for stem in stems:
			var tw := stem.create_tween()
			tw.tween_property(stem, "height", 0.0, 0.3).set_ease(Tween.EASE_IN)
			tw.tween_callback(stem.queue_free)
		for warn in warnings:
			var tw := warn.create_tween()
			tw.tween_property(warn, "color:a", 0.0, 0.25)
			tw.tween_callback(warn.queue_free)
		await wait(0.6)
