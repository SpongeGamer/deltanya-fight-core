extends Node2D

# Финал воспроизводит настоящие атаки других врагов по очереди, без наложения.
# В списке все пять атак Starwalker, затем выбранные атаки остальных боссов.
const STAGES := [
	{"scene": preload("res://fighters/monsters/starwalker/attacks/star_shower/star_shower.tscn"), "seconds": 8.8},
	{"scene": preload("res://fighters/monsters/shroompals/shroompal/attacks/spore_rain/spore_rain.tscn"), "seconds": 13.1},
	{"scene": preload("res://fighters/monsters/starwalker/attacks/wing_wave/wing_wave.tscn"), "seconds": 8.7},
	{"scene": preload("res://fighters/monsters/clippy/attacks/prediction_line/prediction_line.tscn"), "seconds": 10.0},
	{"scene": preload("res://fighters/monsters/starwalker/attacks/true_starwalker/true_starwalker.tscn"), "seconds": 9.0},
	{"scene": preload("res://fighters/monsters/captcha/attacks/symbol_rain/symbol_rain.tscn"), "seconds": 9.0},
	{"scene": preload("res://fighters/monsters/starwalker/attacks/star_drift/star_drift.tscn"), "seconds": 9.8},
	{"scene": preload("res://fighters/monsters/knyaz/attacks/monolog/monolog.tscn"), "seconds": 14.0},
	{"scene": preload("res://fighters/monsters/starwalker/attacks/star_stream/star_stream.tscn"), "seconds": 8.4},
]
const INTRO := 0.55
const BREAK := 0.55
const OUTRO := 0.5

var variation: int = 0
var caster: Node2D

func _ready() -> void:
	add_to_group("serega_finale_remix")
	call_deferred("run")

func get_duration() -> float:
	var duration := INTRO + OUTRO
	for stage in STAGES:
		duration += float(stage.seconds) + BREAK
	return duration

func run() -> void:
	await _wait(INTRO)
	for stage in STAGES:
		var attack: Node2D = stage.scene.instantiate()
		# Оригинальные сцены работают относительно центра душевой клетки.
		if attack is StarwalkerAttack:
			attack.caster = caster as Monster
		add_child(attack)
		if is_instance_valid(caster) and caster.has_method("attack_pulse"):
			caster.call("attack_pulse")
		Sounds.play("snd_power", 0.28)
		await _wait(float(stage.seconds))
		if is_instance_valid(attack):
			attack.queue_free()
		await _wait(BREAK)

func _wait(seconds: float) -> Signal:
	var timer := Timer.new()
	timer.one_shot = true
	timer.process_callback = Timer.TIMER_PROCESS_PHYSICS
	add_child(timer)
	timer.timeout.connect(timer.queue_free)
	timer.start(seconds)
	return timer.timeout
