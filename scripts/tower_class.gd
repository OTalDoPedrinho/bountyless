class_name Tower
extends StaticBody2D

#region Vars
#region Exports
@export var hp_max: int = 100
@export var cost: int
@export var rng: int
@export var damage: int
@export var cooldown: float
@export var is_shooter: bool
@export var is_base: bool
@export var b_scene: PackedScene = preload("res://cenas/towers/player_bullet.tscn")
#endregion

const tile_size: Vector2 = Vector2(32, 32)

var hp: int
var target: Enemy
var waiting := false

@onready var h_bar: ProgressBar = $HealthBar
@onready var cooldown_timer: Timer = $Cooldown
#endregion

func _ready() -> void:
	set_collision_layer_value(3, true) 
	set_collision_mask_value(2, true)
	
	hp = hp_max
	if b_scene == null:
		b_scene = preload("res://cenas/towers/player_bullet.tscn")
	
	cooldown_timer.wait_time = cooldown
	cooldown_timer.timeout.connect(_on_cooldown_timeout)
	cooldown_timer.start()
	
	add_to_group("towers")
	if is_base:
		add_to_group("base")

func _process(delta: float) -> void:
	if hp<hp_max:
		h_bar.visible = true
	h_bar.value = float(hp)*100/float(hp_max)
	
	if Global.wave_10_done and not is_base:
		queue_free()
	
	if Global.restart and not is_base:
		Global.restart = false
		queue_free()

#region Combat
func _on_cooldown_timeout() -> void:
	cooldown_timer.start()
	
	if is_base:
		if Input.is_action_pressed("click"):
			_atk_base(damage)
	else:
		target = _nearest()
		if target and is_instance_valid(target):
			_atk_tower(damage, target)
		
		if target:
			if target.global_position.x > global_position.x:
				$Sprite2D.flip_h = true
			elif target.global_position.x < global_position.x:
				$Sprite2D.flip_h = false

func _nearest():
	var nearest = null
	var nearest_dist = rng
	for i in get_tree().get_nodes_in_group("enemies"):
		var d = global_position.distance_to(i.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = i
	return nearest

#region Atk
func _atk_tower(damage, target):
	
	
	if is_shooter:
		var bullet = b_scene.instantiate()
		var dir = (target.global_position - global_position).normalized()
		bullet.direction = dir
		bullet._owner = self
		bullet.global_position = global_position + dir * 20
		get_parent().add_child(bullet)
	else: #Trap
		if target.global_position.distance_to(global_position)<=rng:
			target.apply_slow()

func _atk_base(damage):
	var bullet = b_scene.instantiate()
	var mouse_pos = get_global_mouse_position()
	var dir = (mouse_pos - global_position).normalized()
	
	if mouse_pos.x > global_position.x:
		$Sprite2D.flip_h = true
	elif mouse_pos.x < global_position.x:
		$Sprite2D.flip_h = false
	
	if dir == Vector2.ZERO:
		return
	
	bullet.direction = dir
	bullet._owner = self
	bullet.global_position = global_position + dir * 20
	get_parent().add_child(bullet)
#endregion

func take_dmg(dano: int):
	hp -= dano
	
	if hp<=0 and not is_base:
		queue_free()
#endregion
