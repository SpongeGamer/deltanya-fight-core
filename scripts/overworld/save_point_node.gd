extends Node2D

signal save_menu_closed

const SaveMenuScene := preload("res://ui/overworld/save_menu.tscn")
var _menu_open := false

func _ready() -> void:
	var anim := get_node_or_null("AnimatedSprite2D")
	if anim and anim is AnimatedSprite2D:
		(anim as AnimatedSprite2D).play("idle")

## Вызывается из DialogueFunction при взаимодействии с точкой.
## Лечит пати, блокирует игрока и открывает меню сохранения.
func open_save_menu() -> void:
	if _menu_open:
		return
	_menu_open = true
	_heal_party()

	# Явно блокируем движение на случай если dialogue_area не успел
	var player := get_tree().get_first_node_in_group("player")
	if is_instance_valid(player):
		player.set_meta("overworld_menu_open", true)
		player.can_move = false
		player.velocity = Vector2.ZERO

	var cl := CanvasLayer.new()
	cl.layer = 20
	get_tree().current_scene.add_child(cl)

	var menu := SaveMenuScene.instantiate()
	cl.add_child(menu)
	var finish := func():
		if not _menu_open:
			return
		_menu_open = false
		save_menu_closed.emit()
		if is_instance_valid(cl) and not cl.is_queued_for_deletion():
			cl.queue_free()
		# Возвращаем управление после закрытия меню
		if is_instance_valid(player):
			player.remove_meta("overworld_menu_open")
			player.can_move = true
	menu.closed.connect(finish)
	menu.tree_exiting.connect(finish)

func _heal_party() -> void:
	if Global.characters.is_empty():
		Global.load_party_characters(false)
	for ch in Global.characters:
		if is_instance_valid(ch):
			# heal() вызывает create_text() которой нужно дерево — ставим HP напрямую
			ch.current_hp = ch.get_max_hp()
			ch.alive = true
	# Сохраняем актуальное HP в PartyData
	for i in Global.party.size():
		if i < Global.characters.size() and is_instance_valid(Global.characters[i]):
			PartyData.save_from_character(Global.party[i], Global.characters[i])
