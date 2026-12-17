extends Node2D

const DIALOGUE_SCENE := preload("res://scenes/prefabs/dialogue_system.tscn")
const VOICE_EGOR := preload("res://globals/sounds/voices/egor_voice.ogg")
const VOICE_KATE := preload("res://globals/sounds/voices/kate_voice.ogg")
const VOICE_NIKITA := preload("res://globals/sounds/voices/nikita_voice.ogg")
const VOICE_SEREGA := preload("res://globals/sounds/voices/serega_voice.ogg")
const PORTRAIT_EGOR := preload("res://assets/portraits/test_egor_light.png")
const PORTRAIT_KATE := preload("res://assets/portraits/test_kate.png")
const PORTRAIT_NIKITA := preload("res://assets/portraits/test_nikita.png")
const PORTRAIT_SEREGA := preload("res://assets/main_characters/light_serega.png")

const ANNE_POS := Vector2(205, 320)
const EGOR_POS := Vector2(322, 365)
const KATE_POS := Vector2(382, 287)

var _white_layer: CanvasLayer
var _white: ColorRect
var _anne: Node2D
var _egor: Node2D
var _kate: Node2D
var _waterfall_player: AudioStreamPlayer
var _waterfall_original_pitch := 1.0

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

func _exit_tree() -> void:
	# Waterfall используется и в других местах: не оставляем его замедленным.
	if is_instance_valid(_waterfall_player):
		_waterfall_player.pitch_scale = _waterfall_original_pitch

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
	_start_finale_music()
	Sounds.play("snd_impact", 0.7)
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

func _start_finale_music() -> void:
	_waterfall_player = Sounds.music.get("waterfall") as AudioStreamPlayer
	if not is_instance_valid(_waterfall_player):
		return
	_waterfall_original_pitch = _waterfall_player.pitch_scale
	_waterfall_player.pitch_scale = 0.72
	# set_music не меняет громкость и не перезапускает уже играющий трек.
	if Sounds.current_song == "waterfall":
		Sounds.stop_music()
	Sounds.set_music("waterfall", 0.22)

func _sounds_above_cue() -> DialogueFunction:
	var cue := DialogueFunction.new()
	cue.target_path = NodePath(".")
	cue.function_name = "_play_sounds_above"
	return cue

func _play_sounds_above() -> void:
	Sounds.play("snd_impact_item", 0.7)
	await get_tree().create_timer(0.4).timeout
	if is_inside_tree():
		Sounds.play("snd_noise", 0.45)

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
		_line("Катя", "Что значит, мы все это время были в гараже?", VOICE_KATE, PORTRAIT_KATE),
		_line("Егор", "А как же... Никита? Ксюша? Аня? Максим? Алина? Денис?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("", "Аня молча всхлипывает...", null, null),
		_line("Катя", "Нет, нет, нет... Да что же это... такое...", VOICE_KATE, PORTRAIT_KATE),
		_sounds_above_cue(),
		_line("", "Вы слышите звуки сверху.", null, null),
		_line("Серега", "Вы чего там забыли внизу? Уронили чего?", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("Егор", "СЕРЕГА?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Серега", "Да я, да. Я говорю - вы зачем вниз спустились?", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("Егор", "Да так... Неважно. Уже нашли что нужно. Прости.", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "А Никита рядом с тобой?", VOICE_KATE, PORTRAIT_KATE),
		_line("Серега", "Ну конечно. Мы же говорили вам, что за водой и сигаретами поедем.", VOICE_SEREGA, PORTRAIT_SEREGA),
		_line("", "Вы дружно ахуели.", null, null),
		_line("Егор", "Точно...", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "Знаете, ребята, пожалуй, потом это обсудим... Давайте выбираться...", VOICE_KATE, PORTRAIT_KATE),
		_line("", "Вы дружно согласились.", null, null)
	]
	dialogue.dialogue = lines
	dialogue.caller = self
	dialogue.release_player_on_finish = false
	layer.add_child(dialogue)
	await dialogue.tree_exited
	await _finish_cutscene()

func _finish_cutscene() -> void:
	# Черный слой находится под диалогами, но над подвалом. Никто не двигается.
	var black_layer := CanvasLayer.new()
	black_layer.layer = 9
	add_child(black_layer)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0, 0)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	black_layer.add_child(black)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade.tween_property(black, "color:a", 1.0, 1.8)
	await fade.finished

	var epilogue: Array[DE] = [
		_line("Никита", "Чего глаза заслезились, ребенок? Случилось чего?", VOICE_NIKITA, PORTRAIT_NIKITA),
		_line("Никита", "Так подарки друзей растрогали?", VOICE_NIKITA, PORTRAIT_NIKITA),
		_line("Егор", "Да, в этом году мы постарались на славу. Ну ничего. Мы же с тобой рядом. Чего ты?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "Все будет хорошо. Давайте собираться...", VOICE_KATE, PORTRAIT_KATE),
		_narration("И вот наши герои выбрались из подвала."),
		_narration("Сами того не понимая, они вылечили Серегу от всех его бед."),
		_narration("Закончилась очередная репетиция, и все собрались у Ани отметить ее день рождения.")
	]
	var dialogue_layer := CanvasLayer.new()
	dialogue_layer.layer = 10
	add_child(dialogue_layer)
	var dialogue = DIALOGUE_SCENE.instantiate()
	dialogue.dialogue = epilogue
	dialogue.caller = self
	dialogue.release_player_on_finish = false
	dialogue_layer.add_child(dialogue)
	await dialogue.tree_exited

	# Штатный переход держит мир черным до расстановки игрока в доме.
	if Sounds.current_song == "waterfall":
		await Sounds.fade_out_current(1.2)
	Global.player_return_position = Vector2.ZERO
	SceneTransition.travel("res://scenes/overworld/final_house_scene.tscn", "Spawnpoint", false)

func _narration(words: String) -> DialogueText:
	# Файлы SFX могут отсутствовать в репозитории: Sounds загружает их при запуске.
	var player: AudioStreamPlayer = Sounds.sounds.get("snd_text")
	var voice: AudioStream = player.stream if is_instance_valid(player) else null
	return _line("", words, voice, null)
