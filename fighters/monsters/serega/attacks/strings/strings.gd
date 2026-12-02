extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

# Щипок струн: с края бокса влетает веер нот, целящийся в душу.
func get_duration() -> float:
	return 12.5

func run() -> void:
	var incoming: Array[Vector2] = [Vector2.DOWN, Vector2.RIGHT, Vector2.UP, Vector2.LEFT]
	for wave in 5:
		var edge: int = wave % 4
		cue_edge(edge, 0)
		await wait(0.5)
		var dir: Vector2 = incoming[edge]
		var tangent: Vector2 = dir.orthogonal()
		var origin: Vector2 = -dir * 94.0 + tangent * randf_range(-22.0, 22.0)
		var aim: Vector2 = (soul_pos() - origin).normalized()
		if aim.length_squared() < 0.01:
			aim = dir
		for k in 5:
			var spread: float = (float(k) - 2.0) * 0.15
			var n = shot(origin, aim.rotated(spread) * 106.0, PINK if k % 2 == 0 else VIOLET, 13, 1, 3.0)
			n.wave_amplitude = 4.0 + float(k % 3)
			n.wave_phase = float(k) * 0.6
		beat()
		await wait(1.7)