extends "res://fighters/monsters/serega/attacks/common/serega_phrases.gd"

# Финальный аккорд — кульминация из четырёх частей.
const RING := preload("res://fighters/monsters/serega/attacks/common/serega_ring.gd")
const ORCHESTRA := preload("res://fighters/monsters/serega/attacks/common/serega_orchestra.gd")
const METRONOME := preload("res://fighters/monsters/serega/attacks/common/serega_metronome.gd")
const SOURCE := preload("res://fighters/monsters/serega/attacks/common/serega_echo_source.gd")

func get_duration() -> float:
	return 30.0

func run() -> void:
	await wait(0.8)

	# I. Аллегро — виниловые круги влетают с двух сторон, партитуры рвутся на осколки.
	group(Vector2(-100, -30), Vector2(92, 30), 0, 1.0)
	await wait(0.55)
	group(Vector2(100, 30), Vector2(-92, -30), 0, -1.0)
	page(Vector2(0, -84), Vector2(0, 40), 0.9)
	beat()
	await wait(2.4)

	# II. Адажио — кольцо резонанса сжимается, оркестр целится в душу.
	var ring = RING.new()
	ring.missing = randi_range(0, 13)
	ring.rotation_direction = -1.0 if randi() % 2 == 0 else 1.0
	field.add_child(ring)
	var orchestra = ORCHESTRA.new()
	orchestra.attack = self
	orchestra.direction = -1.0 if randi() % 2 == 0 else 1.0
	field.add_child(orchestra)
	beat()
	await wait(6.0)

	# III. Скерцо — маятник и блуждающая метка перекрывают поле.
	var metronome = METRONOME.new()
	metronome.attack = self
	field.add_child(metronome)
	var echo_source = SOURCE.new()
	echo_source.attack = self
	echo_source.position = Vector2(-102, -44)
	echo_source.velocity = Vector2(69, 48)
	field.add_child(echo_source)
	beat()
	await wait(6.5)

	# IV. Финал — размеченные фразы со всех сторон.
	var edge: int = -1
	var gap: int = -1
	for i in 4:
		edge = next_edge(edge)
		gap = next_gap(gap)
		cue_edge(edge, 0)
		await wait(0.55)
		phrase(0, 1, gap, 82.0, PALE if i % 2 == 0 else PINK, edge, randf_range(-0.20, 0.20), 0.16)
		beat()
		await wait(1.15)
	for i in 3:
		edge = next_edge(edge)
		gap = next_gap(gap)
		cue_edge(edge, 1)
		await wait(0.55)
		phrase(3, 1, gap, 100.0, RED, edge, 0.18, 0.10)
		beat()
		await wait(0.95)
	await wait(0.35)
	edge = next_edge(edge)
	gap = next_gap(gap)
	phrase(0, 1, gap, 92.0, PALE, edge, 0.0, 0.18)
	beat()
	await wait(1.3)
