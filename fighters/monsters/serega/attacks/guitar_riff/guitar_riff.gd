extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

# Куплет гитары: свет показывает сторону удара, затем струны проходят через
# арену с широким разрывом. Каждая следующая фраза меняет направление.
func get_duration() -> float:
	return 15.0

func run() -> void:
	var edges: Array[int] = [3, 0, 1, 2]
	var gaps: Array[int] = [4, 2, 6, 4]
	await wait(0.6)
	for i in edges.size():
		cue_edge(edges[i], 1)
		await wait(0.85)
		phrase(1, 1, gaps[i], 60.0, VIOLET if i % 2 == 0 else PINK, edges[i])
		beat()
		await wait(2.5)
