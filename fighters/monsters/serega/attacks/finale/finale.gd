extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

# Пять тактов последнего соло: нотный стан и вибрирующие струны с разрывами
# чередуются с веером, преследующим эхом и прямым аккордом.
func get_duration() -> float:
	return 20.0

func run() -> void:
	var edges: Array[int] = [3, 0, 1, 2, 3]
	var gaps: Array[int] = [2, 5, 3, 5, 3]
	var directions: Array[Vector2] = [Vector2.DOWN, Vector2.LEFT, Vector2.UP, Vector2.RIGHT]
	await wait(0.55)
	for i in edges.size():
		var edge: int = edges[i]
		var direction: Vector2 = directions[edge]
		cue_edge(edge, 0)
		await wait(0.85)
		phrase(0 if i % 2 == 0 else 1, 1, gaps[i], 82.0, PALE if i % 2 == 0 else VIOLET, edge)
		beat()
		await wait(0.65)
		var origin: Vector2 = -direction * 84.0
		var remaining := 1.95
		match i % 3:
			0:
				# Веер на позицию души в момент залпа; после вспышки можно уйти.
				var aim := _aim_from(origin, direction)
				for angle in [-0.23, 0.0, 0.23]:
					_fire_note(origin, aim.rotated(angle) * 67.0)
			1:
				# Три отдельных удара, каждый выбирает новую позицию игрока.
				for echo in 3:
					_fire_note(origin, _aim_from(origin, direction) * 72.0)
					if echo < 2:
						await wait(0.22)
				remaining -= 0.44
			2:
				# Прямой аккорд оставляет между нотами коридоры для уклонения.
				var tangent := direction.orthogonal()
				for offset in [-43.0, 0.0, 43.0]:
					_fire_note(origin + tangent * offset, direction * 75.0)
		beat()
		await wait(remaining)

func _aim_from(origin: Vector2, fallback: Vector2) -> Vector2:
	var aim: Vector2 = (soul_pos() - origin).normalized()
	return aim if aim.length_squared() > 0.01 else fallback

func _fire_note(origin: Vector2, velocity: Vector2) -> void:
	var note = shot(origin, velocity, PINK, 14, 0, 3.5)
	note.life = 3.2
