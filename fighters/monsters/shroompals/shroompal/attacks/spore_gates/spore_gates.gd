extends ShroomAttack
## Грибки появляются парами. Безопасная искра проходит между ними;
## второй гриб набухает и выплевывает веер опасных спор.

func get_duration() -> float:
	return 13.5

func run() -> void:
	var r := box_rect()
	await wait(0.35)
	for wave in 4:
		var from_left := wave % 2 == 0
		var y_in := r.position.y + 38.0 if wave < 2 else r.end.y - 38.0
		var y_out := r.end.y - 38.0 if wave < 2 else r.position.y + 38.0
		var entrance := Vector2(r.position.x + 10.0 if from_left else r.end.x - 10.0, y_in)
		var exit := Vector2(r.end.x - 10.0 if from_left else r.position.x + 10.0, y_out)
		var dir := Vector2.LEFT if from_left else Vector2.RIGHT
		var link := GateLink.new()
		link.a = entrance
		link.b = exit
		field.add_child(link)
		var first := _gate(entrance)
		var second := _gate(exit)
		first.scale = Vector2.ZERO
		second.scale = Vector2.ZERO
		first.create_tween().tween_property(first, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
		second.create_tween().tween_property(second, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK)
		sfx("snd_shroom", 0.3)
		await wait(0.5)
		link.create_tween().tween_property(link, "progress", 1.0, 0.65)
		first.scale = Vector2(0.8, 1.2)
		first.create_tween().tween_property(first, "scale", Vector2.ONE, 0.3)
		await wait(0.65)
		second.modulate = Color(1.6, 1.8, 1.8)
		second.create_tween().tween_property(second, "scale", Vector2(1.35, 1.35), 0.45)
		await wait(0.55)
		second.scale = Vector2(0.8, 0.8)
		second.create_tween().tween_property(second, "scale", Vector2.ONE, 0.22)
		puff(exit, COL_SPOT_LIGHT, 12, 45.0)
		sfx("snd_shroom", 0.45)
		for shot in 2:
			for angle in [-0.4, 0.0, 0.4]:
				var d := dir.rotated(angle)
				var p := spore(exit + d * 9.0, d * (62.0 + shot * 8.0) * pace())
				p.graze_points = 3
			await wait(0.25)
		for node in [first, second, link]:
			var fade: Tween = node.create_tween()
			fade.tween_property(node, "modulate:a", 0.0, 0.3)
			fade.tween_callback(node.queue_free)
		await wait(0.5)

func _gate(pos: Vector2) -> Sprite2D:
	var gate := Sprite2D.new()
	gate.texture = TEX_PUFFBALL
	gate.position = pos
	field.add_child(gate)
	return gate

class GateLink extends Node2D:
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var progress := 0.0
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		for p in [a, b]:
			draw_arc(p, 13.0, 0.0, TAU, 24, Color(ShroomAttack.COL_SPOT, 0.5 + 0.15 * sin(t * 9.0)), 1.0)
		for i in range(1, 16):
			var point := a.lerp(b, float(i) / 16.0)
			draw_rect(Rect2(point.round(), Vector2(1, 1)), Color(ShroomAttack.COL_SPOT, 0.35))
		if progress > 0.0 and progress < 1.0:
			var spark := a.lerp(b, progress)
			draw_line(spark - Vector2(3, 0), spark + Vector2(3, 0), ShroomAttack.COL_SPOT_LIGHT, 1.0)
			draw_line(spark - Vector2(0, 3), spark + Vector2(0, 3), ShroomAttack.COL_SPOT_LIGHT, 1.0)
