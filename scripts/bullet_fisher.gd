class_name FisherBullet
extends CharacterBody2D

@export var speed: int = 200
@export var max_distance: float = 50

var _owner: Enemy
var direction: Vector2 = Vector2.RIGHT
var hit: bool = false
var start_pos: Vector2
var returning: bool = false

func _ready() -> void:
	start_pos = global_position
	rotation = direction.angle()
	
	await get_tree().create_timer(2.5).timeout
	queue_free()

func _physics_process(delta: float) -> void:
	if not returning:
		if start_pos.distance_to(global_position) >= max_distance:
			returning = true
	else:
		if is_instance_valid(_owner):
			direction = (_owner.global_position - global_position).normalized()
			rotation = direction.angle()
			if global_position.distance_to(_owner.global_position) < 30:
				queue_free()
				return
		else:
			queue_free()
			return
	
	velocity = direction * speed
	move_and_slide()
	
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider != null:
			if collider.is_in_group("towers"):
				if not hit:
					hit = true
					collider.take_dmg(_owner.damage)
