extends ColorRect

var original_position: Vector2

func _ready() -> void:
	original_position = $Label.position
	
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	var intensity = 2.0
	$Label.position = original_position + Vector2(
		randf_range(-intensity, intensity),
		randf_range(-intensity, intensity)
	)

func _on_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	Global.gold = 20
	Global.restart = true
