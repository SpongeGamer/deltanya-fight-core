extends Node2D

signal storage_closed

const StorageMenuScene := preload("res://ui/overworld/storage_menu.tscn")
var _storage_open := false

func _ready() -> void:
	var anim := get_node_or_null("AnimatedSprite2D")
	if anim and anim is AnimatedSprite2D:
		(anim as AnimatedSprite2D).play("idle")


func open_storage() -> void:
	if _storage_open:
		return
	_storage_open = true
	var player := get_tree().get_first_node_in_group("player")
	if is_instance_valid(player):
		player.set_meta("overworld_menu_open", true)
		player.can_move = false
		player.velocity = Vector2.ZERO

	var anim := get_node_or_null("AnimatedSprite2D")
	if anim and anim is AnimatedSprite2D:
		(anim as AnimatedSprite2D).play("open")

	var cl := CanvasLayer.new()
	cl.layer = 20
	get_tree().current_scene.add_child(cl)

	var menu := StorageMenuScene.instantiate()
	cl.add_child(menu)
	var finish := func():
		if not _storage_open:
			return
		_storage_open = false
		# Возвращаем анимацию сундука обратно в idle
		var a := get_node_or_null("AnimatedSprite2D")
		if a and a is AnimatedSprite2D:
			(a as AnimatedSprite2D).play("idle")
		if is_instance_valid(player):
			player.remove_meta("overworld_menu_open")
			player.can_move = true
		storage_closed.emit()
		if is_instance_valid(cl) and not cl.is_queued_for_deletion():
			cl.queue_free()
	menu.closed.connect(finish)
	menu.tree_exiting.connect(finish)
