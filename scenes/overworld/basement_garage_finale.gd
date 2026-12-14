extends Node2D

const DIALOGUE_SCENE := preload("res://scenes/prefabs/dialogue_system.tscn")
const VOICE_EGOR := preload("res://globals/sounds/voices/egor_voice.ogg")
const VOICE_KATE := preload("res://globals/sounds/voices/kate_voice.ogg")
const VOICE_SEREGA := preload("res://globals/sounds/voices/serega_voice.ogg")
const PORTRAIT_EGOR := preload("res://assets/portraits/test_egor_light.png")
const PORTRAIT_KATE := preload("res://assets/portraits/test_kate.png")
const PORTRAIT_SEREGA := preload("res://assets/main_characters/light_serega.png")

const ANNE_POS := Vector2(258, 314)
const EGOR_POS := Vector2(222, 314)
const KATE_POS := Vector2(294, 314)

var _white_layer: CanvasLayer
var _white: ColorRect
var _anne: Node2D
var _egor: Node2D
var _kate: Node2D

func _ready() -> void:
	# Сначала закрываем новую сцену белым, поэтому игрок не видит пересборку
	# группы и не получает рывок камеры после боя.
	_make_white_cover()
	Global.is_dark_world = false
	Global.party = ["anne", "egor", "kate"]
	await get_tree().process_frame
	_setup_party()
	await get_tree().process_frame
	await _fade_in_and_wake_up()
	_show_dialogue()

func _make_white_cover() -> void:
	# Подхватываем слой предыдущей сцены, не открывая ни одного кадра.
	_white_layer = get_tree().get_first_node_in_group("serega_finale_cover") as CanvasLayer
	if not is_instance_valid(_white_layer):
		_white_layer = CanvasLayer.new()
		_white_layer.layer = 100
		get_tree().root.add_child(_white_layer)
		_white = ColorRect.new()
		_white.name = "White"
		_white.color = Color.WHITE
		_white.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_white_layer.add_child(_white)
		_white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		_white = _white_layer.get_node("White") as ColorRect

func _setup_party() -> void:
	_anne = OverworldParty.spawn_player_if_needed()
	if not is_instance_valid(_anne):
		return
	_anne.global_position = ANNE_POS
	_anne.can_move = false
	OverworldParty.spawn_companions()
	_egor = OverworldParty.get_companion("egor")
	_kate = OverworldParty.get_companion("kate")
	_place_lying(_anne, ANNE_POS)
	_place_lying(_egor, EGOR_POS)
	_place_lying(_kate, KATE_POS)

func _place_lying(actor: Node2D, where: Vector2) -> void:
	if not is_instance_valid(actor):
		return
	actor.global_position = where
	actor.last_direction = Vector2.DOWN
	if actor.has_method("stop_following"):
		actor.stop_following()
	var light := actor.get_node_or_null("LightSprite") as AnimatedSprite2D
	var dark := actor.get_node_or_null("DarkSprite") as AnimatedSprite2D
	if dark:
		dark.visible = false
	if light:
		light.visible = true
		light.rotation = PI / 2.0
		light.play("idle_down")

func _fade_in_and_wake_up() -> void:
	await get_tree().create_timer(0.35).timeout
	var reveal := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	reveal.tween_property(_white, "color:a", 0.0, 2.0)
	await reveal.finished
	_white_layer.queue_free()
	await get_tree().create_timer(0.7).timeout

	# Как у KateBody в starter_black_world: лежачая поза меняется на
	# стоячую целиком, а не вращается на глазах. Герои встают по очереди.
	for actor in [_anne, _egor, _kate]:
		if is_instance_valid(actor):
			var light := actor.get_node_or_null("LightSprite") as AnimatedSprite2D
			if light:
				light.rotation = 0.0
				actor.last_direction = Vector2.DOWN
				actor.call("_play_idle_animation")
		await get_tree().create_timer(0.45).timeout
	await get_tree().create_timer(0.35).timeout

func _line(speaker: String, words: String, voice: AudioStream, portrait: Texture2D) -> DialogueText:
	var line := DialogueText.new()
	line.speaker_name = speaker
	line.text = words
	line.text_speed = 15.0
	line.text_sound = voice
	line.text_volume_db = 4
	line.text_volume_pitch_min = 1.0
	line.text_volume_pitch_max = 1.0
	line.speaker_img = portrait
	return line

func _show_dialogue() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var dialogue = DIALOGUE_SCENE.instantiate()
	var lines: Array[DE] = [
		_line("Катя", "Неужели...", VOICE_KATE, PORTRAIT_KATE),
		_line("Егор", "Да не верю я...", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "Что значит, мы всё это время были в гараже?", VOICE_KATE, PORTRAIT_KATE),
		_line("Егор", "А как же... Никита? Ксюша? Аня? Максим? Алина? Денис?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("", "Аня молча всхлипывает...", null, null),
		_line("Катя", "Нет, нет, нет... Да что же это... такое...", VOICE_KATE, PORTRAIT_KATE),
		_line("", "Вы слышите звуки сверху.", null, null),
		_line("Серега", "Вы чего там забыли внизу? Уронили чего?", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("Егор", "СЕРЕГА?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Серега", "Да я, да. Я говорю - вы зачем вниз спустились?", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("Егор", "Да так... Неважно. Уже нашли что нужно. Прости.", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "А Никита рядом с тобой?", VOICE_KATE, PORTRAIT_KATE),
		_line("Серега", "Ну конечно. Мы же говорили вам, что за водой и сигаретами поедем.", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("", "Вы дружно ахуели.", null, null),
		_line("Егор", "Точно...", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "[i]Шёпотом:[/i] Знаете, ребята, пожалуй, потом это обсудим... Давайте выбираться...", VOICE_KATE, PORTRAIT_KATE),
		_line("", "Вы дружно согласились.", null, null)
	]
	dialogue.dialogue = lines
	dialogue.caller = self
	dialogue.release_player_on_finish = false
	layer.add_child(dialogue)
	# Катсцена заканчивается на месте: до следующей сцены движение не включаем.
