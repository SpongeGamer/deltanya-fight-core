extends "res://fighters/monsters/serega/attacks/common/serega_attack.gd"

# Глиссандо: клавиши ссыпаются по диагонали в медленном, читаемом ритме.
# Между соседними клавишами всегда есть щель - просто иди в ногу с каскадом.
func get_duration() -> float:
	return 15.0

func run() -> void:
	var descending := true
	for sweep in 3:
		for c in 8:
			var idx := (7 - c) if descending else c
			var x := -66.0 + float(idx) * 19.0
			shot(Vector2(x, -88.0), Vector2(0.0, 118.0), PALE if c % 2 == 0 else PINK, 11, 4, 4.5)
			await wait(0.42)
		await wait(0.55)
		var side := -1 if descending else 1
		shot(Vector2(-side * 86.0, 34.0), Vector2(side * 92.0, 0.0), VIOLET, 11, 1, 3.0)
		await wait(0.9)
		descending = not descending