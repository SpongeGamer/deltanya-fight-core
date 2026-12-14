extends "res://scenes/bar/fight_trigger.gd"

const DIALOGUE_SCENE := preload("res://scenes/prefabs/dialogue_system.tscn")
const SEREGA := preload("res://fighters/monsters/serega/seroga.tscn")
const VOICE_SEREGA := preload("res://globals/sounds/voices/serega_voice.ogg")
const VOICE_EGOR := preload("res://globals/sounds/voices/egor_voice.ogg")
const VOICE_KATE := preload("res://globals/sounds/voices/kate_voice.ogg")
const PORTRAIT_EGOR := preload("res://assets/portraits/test_egor.png")
const PORTRAIT_KATE := preload("res://assets/portraits/test_kate.png")

var _started := false
var _paths_remaining := 0
var _final_directions: Dictionary = {}
signal paths_finished

func _on_final_trigger_body_entered(body: Node2D) -> void:
	if _started or not body.is_in_group("player") or Global.battle_in_progress:
		return
	_started = true
	body.can_move = false
	body.velocity = Vector2.ZERO
	Global.set_flag("dialogue_in_progress")
	_run_cutscene(body)

func _run_cutscene(player: Node2D) -> void:
	Sounds.fade_out_current(2.0)
	var actors: Array[Node2D] = [player]
	for key in ["egor", "kate"]:
		var companion := OverworldParty.get_companion(key)
		if is_instance_valid(companion):
			actors.append(companion)
	_paths_remaining = actors.size()
	
	# Финальная группа останавливается одним рядом перед Серегой. Цель
	# привязана к триггеру, поэтому Катя больше не уходит за пределы кадра.
	var row_center: Vector2 = $FinalTrigger.global_position + Vector2(0, -525)
	var row_targets: Dictionary = {
		player: row_center + Vector2(0, 0),
		OverworldParty.get_companion("egor"): row_center + Vector2(-40, 0),
		OverworldParty.get_companion("kate"): row_center + Vector2(40, 0)
	}
	_final_directions = {}
	for actor in actors:
		if actor == player:
			_final_directions[actor] = Vector2.UP
		elif actor == OverworldParty.get_companion("egor"):
			_final_directions[actor] = Vector2.UP
		else:
			_final_directions[actor] = Vector2.UP
		actor.cutscene_path_finished.connect(_on_path_finished.bind(actor), CONNECT_ONE_SHOT)
		var path: Array[Vector2] = [row_targets[actor] as Vector2]
		actor.start_cutscene_path(path)
	await paths_finished
	# В темноте виден только силуэт. Лицо станет различимо позднее, в диалоге.
	var light := create_tween()
	light.tween_property($SeregaSprite, "modulate", Color(0.26, 0.26, 0.3, 1), 1.6)
	await light.finished
	_show_final_dialogue()

func _on_path_finished(actor: Node2D) -> void:
	actor.last_direction = _final_directions.get(actor, Vector2.UP)
	actor._play_idle_animation()
	_paths_remaining -= 1
	if _paths_remaining == 0:
		paths_finished.emit()

func _line(speaker: String, words: String, voice: AudioStream, portrait: Texture2D, speed: float, volume: int) -> DialogueText:
	var line := DialogueText.new()
	line.speaker_name = speaker
	line.speaker_img = portrait
	line.text = words
	line.text_speed = speed
	line.text_sound = voice
	line.text_volume_db = volume
	line.text_volume_pitch_min = 1.0
	line.text_volume_pitch_max = 1.0
	return line

func _egor(words: String) -> DialogueText:
	return _line("Егор", words, VOICE_EGOR, PORTRAIT_EGOR, 12.0, 10)

func _kate(words: String) -> DialogueText:
	return _line("Катя", words, VOICE_KATE, PORTRAIT_KATE, 16.0, 4)

func _voice(speaker: String, words: String) -> DialogueText:
	return _line(speaker, words, VOICE_SEREGA, null, 16.0, 10)

func _function(method: String) -> DialogueFunction:
	var entry := DialogueFunction.new()
	entry.target_path = NodePath(".")
	entry.function_name = method
	return entry

func _show_final_dialogue() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var dialogue = DIALOGUE_SCENE.instantiate()
	var lines: Array[DE] = [
		_voice("???", "Не шумите. Иначе снова собьетесь."),
		_egor("Кто здесь? Покажись!"),
		_voice("???", "Зачем? Вы все равно уйдете, как только найдете выход."),
		_kate("Мы никого здесь не оставим."),
		_voice("???", "Я уже слышал такие слова. Потом стало тихо. Надолго."),
		_egor("Подожди... Мы тебя знаем?"),
		_voice("???", "Внизу вы звали меня. Снова и снова. А теперь пришли сами."),
		_kate("Внизу?.. Серега?"),
		_function("reveal_serega"),
		_voice("Серега", "Я слышал. Каждое слово. Но дверь так и не открылась."),
		_egor("Если это правда ты, пойдем с нами. Хватит здесь сидеть."),
		_voice("Серега", "А когда вы проснетесь? Забудете, что оставили меня в тишине?"),
		_kate("Нет. Мы не уйдем без тебя."),
		_voice("Серега", "Тогда останьтесь. Послушайте до конца."),
		_function("start_serega_battle")
	]
	dialogue.dialogue = lines
	dialogue.caller = self
	dialogue.release_player_on_finish = false
	layer.add_child(dialogue)

func reveal_serega() -> void:
	var light := create_tween()
	light.tween_property($SeregaSprite, "modulate", Color(0.68, 0.68, 0.7, 1), 1.2)

func start_serega_battle() -> void:
	if Global.battle_in_progress:
		return
	Global.clear_flag("dialogue_in_progress")
	Global.monsters.clear()
	Global.monsters.append(SEREGA.instantiate())
	Global.load_party_characters()
	_start_battle("res://scenes/battle/battle.tscn")
