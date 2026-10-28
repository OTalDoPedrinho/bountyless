class_name Enemy
extends CharacterBody2D

#region Exports
@export var hp_max: int = 100
@export var drop: int
@export var speed: int
@export var rng: int
@export var damage: int
@export var cooldown: float
@export var is_shooter: bool
@export var b_scene: PackedScene = preload("res://cenas/enemies/enemy_bullet.tscn")
@export var g_scene: PackedScene = preload("res://cenas/gold_coin.tscn")
#endregion

var hp: int
var direction: Vector2 = Vector2.ZERO
var target
var waiting

@onready var h_bar: ProgressBar = $HealthBar
@onready var cooldown_timer: Timer = $Cooldown

var move_target
var shoot_target
var slow_multiplier: float = 1.0
var slow_timer: float = 0.0

func apply_slow() -> void:
	slow_multiplier = 0.5
	slow_timer = 1.5

func _ready() -> void:
	set_collision_layer_value(2, true) 
	set_collision_mask_value(3, true)
	
	hp = hp_max
	
	cooldown_timer.wait_time = cooldown
	cooldown_timer.start()
	add_to_group("enemies")

func _process(delta: float) -> void:
	if hp<hp_max:
		h_bar.visible = true
	h_bar.value = float(hp)*100/float(hp_max)
	
	if waiting:
		return
	
	shoot_target = _nearest()
	
	if shoot_target:
		move_target = shoot_target
	else:
		move_target = $"../Base"
	
	if shoot_target:
		waiting = true
		await cooldown_timer.timeout
		waiting = false
		if is_instance_valid(shoot_target) and (global_position.x<640 and global_position.x>0) and (global_position.y>0 and global_position.y<360):
			_atk(damage, shoot_target)
		cooldown_timer.start()

func _physics_process(delta: float) -> void:
	if slow_timer > 0.0:
		slow_timer -= delta
		if slow_timer <= 0.0:
			slow_multiplier = 1.0
	
	if move_target and is_instance_valid(move_target):
		direction = (move_target.global_position - global_position).normalized()
	else:
		direction = Vector2.ZERO
	
	if direction.x > 0:
		$Sprite2D.flip_h = true
	elif direction.x < 0:
		$Sprite2D.flip_h = false
	
	if _nearest()==null:
		velocity = direction * speed * slow_multiplier   # ✅ aplica o multiplicador
	move_and_slide()

func _nearest():
	var nearest = null
	var nearest_dist = rng
	for i in get_tree().get_nodes_in_group("towers"):
		var d = global_position.distance_to(i.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = i
	return nearest

func _atk(dano, target):
	if is_shooter:
		var bullet = b_scene.instantiate()
		var dir = (target.global_position - global_position).normalized()
		bullet.direction = dir
		bullet._owner = self
		bullet.global_position = global_position + dir * 20
		get_parent().add_child(bullet)
	else: #fisher
		velocity=Vector2.ZERO
		
		b_scene = preload("res://cenas/enemies/fisher_bullet.tscn")
		var bullet = b_scene.instantiate()
		var dir = (target.global_position - global_position).normalized()
		bullet.direction = dir
		bullet._owner = self
		bullet.global_position = global_position + dir * 20
		get_parent().add_child(bullet)

func take_dmg(dano):
	hp-=dano
	
	if hp<=0:
		for i in range(drop/5):
			var gold = g_scene.instantiate()
			get_parent().add_child(gold)
			gold.global_position = global_position + Vector2(randf_range(-16, 16), randf_range(-16, 16))
		queue_free()
