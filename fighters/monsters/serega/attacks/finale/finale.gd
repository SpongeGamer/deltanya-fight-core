extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

func get_duration() -> float:
	return 20.0

func run() -> void:
	# Финал повторяет только одну знакомую механику: партитура входит с края,
	# а светлая пауза из трех нот показывает безопасный коридор.
	# Удары не накладываются друг на друга и не используют случайный выбор.
	var edges: Array[int] = [0, 1, 2, 3, 0]
	var gaps: Array[int] = [3, 5, 2, 6, 4]
	await wait(0.6)
	for i in edges.size():
		cue_edge(edges[i], 0)
		await wait(0.9)
		phrase(0, 1, gaps[i], 64.0, PALE if i < 4 else PINK, edges[i])
		beat()
		# Предыдущая партитура успевает исчезнуть до следующей.
		await wait(2.7)
