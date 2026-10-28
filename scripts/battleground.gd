extends Node2D

var wave: int = 0
var shown_go: bool = false
var alive

var bss_scene = preload("res://cenas/enemies/shrimp_cowboy.tscn")

var c_scene = preload("res://cenas/towers/cannon.tscn")
var c_press = false
var s_scene = preload("res://cenas/towers/shooter.tscn")
var s_press = false
var t_scene = preload("res://cenas/towers/trap.tscn")
var t_press = false

@export var enemies: Array[PackedScene]

@onready var spawn_timer: Timer = $SpawnTimer
@onready var run_button = $RunButton
@onready var gold_label = $GoldLabel
@onready var wave_label = $WaveLabel

func _ready() -> void:
	run_button.pressed.connect(_on_run_button_pressed)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()

func _process(delta: float) -> void:
	alive = get_tree().get_node_count_in_group("enemies")
	$RunButton.disabled = alive > 0
	
	if wave==10 and alive<=0 and not Global.wave_10_done:
		Global.wave_10_done = true
		$EndGame.visible = true
		$EndGame/UWon.playing = true
		#get_tree().paused = true
	
	if Global.running:
		$Towers.visible = false
	else:
		$Towers.visible = true
	
	gold_label.text = "Gold: " + str(Global.gold)
	wave_label.text = "Wave #" + str(wave)
	
	if $Base:
		if $Base.hp<=0 and not shown_go:
			shown_go = true
			#$GameOver.visible = true
			$GameOver/Button.disabled = false
			
			var tween = create_tween()
			tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
			
			tween.tween_property($GameOver, "modulate", Color(1, 1, 1, 1), 0.5)
			
			tween.tween_callback(func(): get_tree().paused = true)
			
			for i in get_tree().get_nodes_in_group("towers"):
				i.queue_free()
			for i in get_tree().get_nodes_in_group("enemies"):
				i.queue_free()
			
			$GameOver/ULost.play()
	
	#region Press
	if c_press:
		$CannonGhost.visible = true
		$CannonGhost.global_position = get_global_mouse_position().snapped(Vector2(32,32)) + Vector2(32,32)/2
		await get_tree().create_timer(.1).timeout
	if s_press:
		$ShooterGhost.visible = true
		$ShooterGhost.global_position = get_global_mouse_position().snapped(Vector2(32,32)) + Vector2(32,32)/2
		await get_tree().create_timer(.1).timeout
	if t_press:
		$TrapGhost.visible = true
		$TrapGhost.global_position = get_global_mouse_position().snapped(Vector2(32,32)) + Vector2(32,32)/2
		await get_tree().create_timer(.1).timeout
	#endregion

func _on_spawn_timer_timeout() -> void:
	if not Global.running:
		return
	
	if wave<10:
		var count = (wave + 1) * 3
		for i in range(count):
			var enemy = enemies.pick_random().instantiate()
			enemy.global_position = _random_edge_pos()
			add_child(enemy)
		
		Global.running = false
		wave += 1
	else:
		spawn_timer.queue_free()
		var boss = bss_scene.instantiate()
		boss.global_position = _random_edge_pos()
		add_child(boss)

func _on_run_button_pressed():
	Global.running = true

func _random_edge_pos() -> Vector2:
	var side = randi() % 4
	match side:
		0: return Vector2(randi_range(0, 640), -32)
		1: return Vector2(randi_range(0, 640), 392)
		2: return Vector2(-32, randi_range(0, 360))
		3: return Vector2(672, randi_range(0, 360))
	return Vector2.ZERO

func _on_cannon_button_pressed() -> void:
	if Global.gold>=20:
		Global.gold -= 20
		
		c_press = true

func _on_shooter_button_pressed() -> void:
	if Global.gold>=10:
		Global.gold -= 10
		
		s_press = true

func _on_trap_button_pressed() -> void:
	if Global.gold>=5:
		Global.gold -= 5
		
		t_press = true

func _on_salmon_button_pressed() -> void:
	if Global.gold>=10:
		Global.gold -= 10

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse_pos = get_global_mouse_position().snapped(Vector2(32, 32)) + Vector2(32, 32) / 2
		if _is_cell_occupied(mouse_pos):
			return
		
		if c_press and get_global_mouse_position().distance_to($Base.global_position)<=128:
			c_press = false
			var tower = c_scene.instantiate()
			get_parent().add_child(tower)
			tower.global_position = get_global_mouse_position().snapped(Vector2(32, 32)) + Vector2(32, 32) / 2
			$CannonGhost.visible = false
		if s_press and get_global_mouse_position().distance_to($Base.global_position)<=128:
			s_press = false
			var tower = s_scene.instantiate()
			get_parent().add_child(tower)
			tower.global_position = get_global_mouse_position().snapped(Vector2(32, 32)) + Vector2(32, 32) / 2
			$ShooterGhost.visible = false
		if t_press and get_global_mouse_position().distance_to($Base.global_position)<=128:
			t_press = false
			var tower = t_scene.instantiate()
			get_parent().add_child(tower)
			tower.global_position = get_global_mouse_position().snapped(Vector2(32, 32)) + Vector2(32, 32) / 2
			$TrapGhost.visible = false

func _is_cell_occupied(pos: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collision_mask = 1 # Ajuste para a layer das suas torres
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var result = space_state.intersect_point(query)
	return result.size() > 0

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://cenas/main_menu.tscn")
