extends ShroomAttack
## Котогрибы за стенками занимают ряды, раздуваются и выдувают споры.
## На следующем залпе они появляются с другой стороны коробки.
const ROW_SETS: Array = [[0, 2, 4], [1, 3, 4], [0, 1, 3], [0, 2, 4]]
var cats: Array[Sprite2D] = []
var guides: Array[ColorRect] = []

func get_duration() -> float:
	return 13.0

func run() -> void:
	var r := box_rect()
	for i in 3:
		var cat := Sprite2D.new()
		cat.texture = TEX_MINI_CAT
		cat.hframes = 2
		cat.frame = i % 2
		cat.modulate.a = 0.0
		over.add_child(cat)
		cats.append(cat)
		var guide := ColorRect.new()
		guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
		guide.color = Color(COL_SPOT, 0.0)
		field.add_child(guide)
		field.move_child(guide, 0)
		guides.append(guide)
	await wait(0.35)
	for wave in 4:
		var direction := 1.0 if wave % 2 == 0 else -1.0
		var edge := r.position.x if direction > 0 else r.end.x
		for i in 3:
			var y := r.position.y + (float(ROW_SETS[wave][i]) + 0.5) * r.size.y / 5.0
			var cat := cats[i]
			cat.position = Vector2(edge - direction * 19.0, y)
			cat.modulate.a = 0.0
			var entrance := cat.create_tween().set_parallel(true)
			entrance.tween_property(cat, "position:x", edge - direction * 9.0, 0.35)
			entrance.tween_property(cat, "modulate:a", 1.0, 0.25)
			cat.flip_h = direction < 0
			cat.scale = Vector2(0.7, 0.7)
			cat.create_tween().tween_property(cat, "scale", Vector2(1.2, 0.85), 0.55)
			var guide := guides[i]
			guide.position = Vector2(r.position.x, y - 6.0)
			guide.size = Vector2(r.size.x, 12.0)
			guide.color.a = 0.0
			var tw := guide.create_tween()
			tw.tween_property(guide, "color:a", 0.15, 0.35)
			tw.tween_property(guide, "color:a", 0.05, 0.25)
		sfx("snd_shroom", 0.3)
		await wait(0.7)
		for n in 4:
			for i in 3:
				var cat := cats[i]
				var pos := Vector2(edge + direction * 5.0, cat.position.y)
				var p := spore(pos, Vector2(direction * (68.0 + n * 3.0) * pace(), 0.0))
				p.sway_amp = 2.0
				p.sway_phase = n * 0.8 + i
				p.graze_points = 3
				cat.frame = 1 - cat.frame
				if n == 0:
					cat.scale = Vector2(0.8, 1.15)
					cat.create_tween().tween_property(cat, "scale", Vector2.ONE, 0.2)
					puff(pos, COL_SPOT_LIGHT, 5, 25.0)
			if n == 0:
				sfx("snd_shroom", 0.42)
			await wait(0.18)
		for guide in guides:
			guide.create_tween().tween_property(guide, "color:a", 0.0, 0.2)
		await wait(0.65)
		for cat in cats:
			cat.create_tween().tween_property(cat, "modulate:a", 0.0, 0.3)
		await wait(0.4)
	for cat in cats:
		cat.create_tween().tween_property(cat, "modulate:a", 0.0, 0.3)
