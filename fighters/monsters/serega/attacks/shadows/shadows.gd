extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

# Тени: удар-лезвие и два его следа проносятся под разными углами.
func get_duration() -> float:
	return 16.0

func run() -> void:
	var edge: int = -1
	var gap: int = -1
	var tints: Array[Color] = [RED, VIOLET, PALE]
	for wave in 4:
		for echo in 3:
			edge = next_edge(edge)
			gap = next_gap(gap)
			cue_edge(edge, 1)
			await wait(0.5)
			phrase(3, 1, gap, 100.0 - echo * 8.0, tints[echo], edge, (echo - 1) * 0.24, 0.1 + 0.05 * echo)
			beat()
			await wait(0.42)
		await wait(1.05)