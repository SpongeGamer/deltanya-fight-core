extends "res://fighters/monsters/serega/attacks/common/serega_attack.gd"

# Карусель нотоносца: два встречных кольца с брешью, между ними - прицельные ноты.
const RING := preload("res://fighters/monsters/serega/attacks/common/serega_ring.gd")

func get_duration() -> float:
	return 13.0

func run() -> void:
	await wait(0.4)
	for round in 2:
		var first = RING.new()
		first.missing = randi_range(0, 13)
		first.rotation_direction = 1.0 if round % 2 == 0 else -1.0
		field.add_child(first)
		beat()
		await wait(1.9)
		var second = RING.new()
		second.missing = (first.missing + 7) % 14
		second.rotation_direction = -first.rotation_direction
		field.add_child(second)
		beat()
		await wait(1.2)
		for i in 3:
			var side: int = -1 if i % 2 == 0 else 1
			var n = shot(Vector2(side * 88, 18.0 * side), Vector2(-side * 112, -8.0 * side), PINK if i % 2 == 0 else VIOLET, 13, 1, 3.2)
			n.wave_amplitude = 5.0
			await wait(0.8)
		await wait(0.6)
