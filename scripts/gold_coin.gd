class_name GoldCoin
extends Area2D

var value = 5

func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)

func _on_mouse_entered():
	Global.gold+=value
	print(str(Global.gold))
	
	$PickupCoin.play()
	await $PickupCoin.finished
	queue_free()
