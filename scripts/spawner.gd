extends Node2D

@onready var enemy_cooldown := %enemy_cooldown
@onready var marker_1 = %marker_1
@onready var marker_2 = %marker_2
@onready var marker_3 = %marker_3
@onready var marker_4 = %marker_4
@onready var marker_5 = %marker_5
@onready var marker_6 = %marker_6
@onready var marker_7 = %marker_7
@onready var marker_8 = %marker_8

@export var enemy_scene: PackedScene

func _physics_process(delta: float) -> void:
	if Global._is_game_over :
		return
	
	if enemy_cooldown.is_stopped():
		spawn()
	

func spawn() -> void:
	var randomly_chosen_marker: Marker2D = [marker_1, marker_2,marker_3,marker_3,marker_4,marker_5,marker_6,marker_7,marker_8].pick_random()
	var enemy = enemy_scene.instantiate() as Node2D
	enemy.global_position = randomly_chosen_marker.global_position
	enemy_cooldown.start()
	get_tree().current_scene.add_child(enemy)
