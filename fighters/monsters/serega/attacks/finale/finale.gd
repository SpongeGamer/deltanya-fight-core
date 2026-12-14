extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

func get_duration() -> float:
	return 20.0

func run() -> void:
	# Финальный рифф: предупреждение, один удар, затем пауза.
	# Паттерны идут на фиксированный счет и не накладываются.
	var edges: Array[int] = [0, 1, 2, 3, 0]
	var gaps: Array[int] = [3, 5, 2, 6, 4]
	await wait(0.6)
	for i in edges.size():
		cue_edge(edges[i], 1)
		await wait(0.9)
		phrase(1, 1, gaps[i], 64.0, PALE if i < 4 else PINK, edges[i])
		beat()
		# Предыдущая волна исчезает до следующей.
		await wait(2.7)
