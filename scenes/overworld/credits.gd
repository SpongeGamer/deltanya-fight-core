extends Node2D

func _ready() -> void:
	visible = false

func _start() -> void:
	visible = true
	Sounds.set_music("bad", 0.3)
	
	# 1. Слой для затемнения (фон) — слой 5
	var cl_bg := CanvasLayer.new()
	cl_bg.layer = 5 
	get_tree().current_scene.add_child(cl_bg)
	
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cl_bg.add_child(overlay)

	# 2. Слой для ТИТРОВ — слой 6 (должен быть ВЫШЕ слоя 5)
	var cl_text := CanvasLayer.new()
	cl_text.layer = 6
	get_tree().current_scene.add_child(cl_text)
	
	# Переносим сам узел титров (self) в этот новый слой
	get_parent().remove_child(self)
	cl_text.add_child(self)
	
	# Теперь затемняем только слой 5
	var fade := create_tween()
	fade.tween_property(overlay, "color:a", 1.0, 1.5)
	await fade.finished

	# Скроллим Credits вверх
	var total_height := _get_content_height()
	var start_y := 300.0
	var end_y   := -total_height - 100.0
	position.y  = start_y

	var scroll := create_tween()
	scroll.tween_property(self, "position:y", end_y, total_height * 0.055)
	await scroll.finished

	# Прохождение открывает новый титульный экран независимо от слота.
	Global.mark_game_completed()
	_finish_to_title()

func _finish_to_title() -> void:
	# Музыка затихает одновременно с осветлением, а не обрывается.
	Sounds.fade_out_current(2.2)
	var white_layer := CanvasLayer.new()
	white_layer.layer = 100
	white_layer.add_to_group("credits_title_white")
	get_tree().root.add_child(white_layer)
	var white := ColorRect.new()
	white.name = "White"
	white.color = Color(1.0, 1.0, 1.0, 0.0)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	white_layer.add_child(white)
	white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var fade := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade.tween_interval(0.25)
	fade.tween_callback(Callable(Sounds, "play").bind("mus_cymbal", 0.8))
	fade.tween_property(white, "color:a", 1.0, 2.3)
	await fade.finished

	# Белый слой живет в root и не пропадает на кадр при смене сцены.
	var cymbal := Sounds.sounds.get("mus_cymbal") as AudioStreamPlayer
	if is_instance_valid(cymbal) and cymbal.playing:
		await cymbal.finished
	var error := get_tree().change_scene_to_file("res://scenes/menus/title_screen/title_screen.tscn")
	if error != OK:
		white_layer.queue_free()
		push_error("Не удалось открыть главное меню: %s" % error_string(error))

func _get_content_height() -> float:
	var max_y := 0.0
	for child in get_children():
		if child is Control:
			max_y = maxf(max_y, child.position.y + child.size.y)
		elif child is Node2D:
			max_y = maxf(max_y, child.position.y)
	return max_y if max_y > 0.0 else 800.0
