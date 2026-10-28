extends CanvasLayer

var original_position: Vector2

func _ready() -> void:
	original_position = $Label.position

func _process(delta: float) -> void:
	var intensity = 2.0
	$Label.position = original_position + Vector2(
		randf_range(-intensity, intensity),
		randf_range(-intensity, intensity)
	)
