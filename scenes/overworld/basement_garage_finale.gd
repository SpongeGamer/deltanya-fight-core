extends Node2D

const DIALOGUE_SCENE := preload("res://scenes/prefabs/dialogue_system.tscn")
const VOICE_EGOR := preload("res://globals/sounds/voices/egor_voice.ogg")
const VOICE_KATE := preload("res://globals/sounds/voices/kate_voice.ogg")
const PORTRAIT_EGOR := preload("res://assets/portraits/test_egor.png")
const PORTRAIT_KATE := preload("res://assets/portraits/test_kate.png")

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
	_white_layer = CanvasLayer.new()
	_white_layer.layer = 100
	add_child(_white_layer)
	_white = ColorRect.new()
	_white.color = Color.WHITE
	_white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_white_layer.add_child(_white)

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
	var reveal := create_tween()
	reveal.tween_property(_white, "color:a", 0.0, 1.2)
	await reveal.finished
	await get_tree().create_timer(0.45).timeout
	var rise := create_tween().set_parallel(true)
	for actor in [_anne, _egor, _kate]:
		if is_instance_valid(actor):
			var light := actor.get_node_or_null("LightSprite") as AnimatedSprite2D
			if light:
				rise.tween_property(light, "rotation", 0.0, 0.55)
	await rise.finished
	for actor in [_anne, _egor, _kate]:
		if is_instance_valid(actor):
			actor.last_direction = Vector2.DOWN
			actor.call("_play_idle_animation")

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
	dialogue.dialogue = [
		_line("", "Мы вернулись...", null, null),
		_line("Егор", "Все целы?", VOICE_EGOR, PORTRAIT_EGOR),
		_line("Катя", "Да. И мы больше никого не оставим одного.", VOICE_KATE, PORTRAIT_KATE)
	]
	dialogue.caller = self
	dialogue.release_player_on_finish = false
	layer.add_child(dialogue)
	await dialogue.tree_exited
	if is_instance_valid(_anne):
		_anne.can_move = true
	if is_instance_valid(_egor):
		_egor.start_following()
	if is_instance_valid(_kate):
		_kate.start_following()
