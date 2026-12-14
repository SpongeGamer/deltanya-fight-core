extends "res://scripts/overworld/dialogue_area_2d.gd"

# Перед первым диалогом группа собирается в небольшую формацию, чтобы герои
# не стояли друг в друге и выглядели как команда.
var _watching := false
var _last_index := -1
var _paused_followers: Array[Companion] = []
var _formation_started := false
var _formation_directions: Dictionary = {}

func _process(delta: float) -> void:
	super._process(delta)
	if is_instance_valid(_active_dialogue_system):
		if not _watching:
			_watching = true
			for key in ["kate", "egor", "nikita"]:
				var member := OverworldParty.get_companion(key) as Companion
				if is_instance_valid(member) and member.following:
					_paused_followers.append(member)
					member.stop_following()
			_start_first_dialogue_formation()
		var index: int = _active_dialogue_system.current_dialogue_item
		if index != _last_index and index >= 0 and index < _active_dialogue_system.dialogue.size():
			_last_index = index
			var entry: DE = _active_dialogue_system.dialogue[index]
			if entry is DialogueText:
				_turn_group(entry.speaker_name)
	elif _watching:
		_watching = false
		_last_index = -1
		for member in _paused_followers:
			if is_instance_valid(member):
				member.start_following()
		_paused_followers.clear()

func _start_first_dialogue_formation() -> void:
	if _formation_started or not is_instance_valid(player_node):
		return
	_formation_started = true

	# Аня идет немного вперед и остается внизу треугольника.
	# Егор и Катя располагаются выше и смотрят друг на друга.
	var center := player_node.global_position + Vector2(0, -52)
	var targets := {
		player_node: center + Vector2(0, 24),
		OverworldParty.get_companion("egor"): center + Vector2(-34, -18),
		OverworldParty.get_companion("kate"): center + Vector2(34, -18)
	}
	_formation_directions = {
		player_node: Vector2.DOWN,
		OverworldParty.get_companion("egor"): Vector2.RIGHT,
		OverworldParty.get_companion("kate"): Vector2.LEFT
	}

	for actor in targets:
		if not is_instance_valid(actor):
			continue
		var path: Array[Vector2] = [targets[actor] as Vector2]
		actor.start_cutscene_path(path)
		# Завершаем движение именно в заданном направлении, а не по пути.
		actor.cutscene_path_finished.connect(
			_on_formation_path_finished.bind(actor),
			CONNECT_ONE_SHOT
		)

func _on_formation_path_finished(actor: Node2D) -> void:
	if not is_instance_valid(actor) or not _formation_directions.has(actor):
		return
	actor.last_direction = _formation_directions[actor]
	actor.call("_play_idle_animation")

func _turn_group(speaker: String) -> void:
	var people: Array[Node2D] = []
	if is_instance_valid(player_node):
		people.append(player_node)
	for member in _paused_followers:
		if is_instance_valid(member):
			people.append(member)
	var key_by_name := {"Катя": "kate", "Егор": "egor", "Никита": "nikita"}
	var actor: Node2D = player_node if speaker == "" else null
	if key_by_name.has(speaker):
		actor = OverworldParty.get_companion(key_by_name[speaker]) as Node2D
	if not is_instance_valid(actor):
		return
	var center := Vector2.ZERO
	var count: int = 0
	for person in people:
		if person != actor:
			_face(person, actor.global_position - person.global_position)
			center += person.global_position
			count += 1
	if count > 0:
		_face(actor, center / float(count) - actor.global_position)

func _face(person, direction: Vector2) -> void:
	if direction.length_squared() < 1.0:
		return
	person.last_direction = direction.normalized()
	person.call("_play_idle_animation")
