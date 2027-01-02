class_name StageExit
extends CanvasLayer
## Leaves a cleared stage: waits a moment, fades to black and opens the stage select,
## by way of the screen of the chip just won, if there is one.
## Freeing it before then calls the exit off.


func _init(delay: float, fade_time: float, chip_id := "") -> void:
	# Over the HUD and under the pause menu.
	layer = 8
	var black := ColorRect.new()
	black.color = Color(Color.BLACK, 0.0)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)
	ready.connect(func() -> void:
		var tween := create_tween()
		tween.tween_interval(delay)
		tween.tween_property(black, "color:a", 1.0, fade_time)
		tween.tween_callback(SceneRouter.show_mission_select if chip_id.is_empty()
				else SceneRouter.show_chip_award.bind(chip_id)))
