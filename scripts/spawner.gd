extends Node2D

var enemy_times_kills: float 
@onready var enemy_cooldown := %enemy_cooldown #timer
@onready var marker_1 = %marker_1
@onready var marker_2 = %marker_2
@onready var marker_3 = %marker_3
@onready var marker_4 = %marker_4
@onready var marker_5 = %marker_5
@onready var marker_6 = %marker_6
@onready var marker_7 = %marker_7
@onready var marker_8 = %marker_8

@export var base_interval: float = 2.0
@export var min_interval: float = 0.25
@export var decay_per_kill: float = 0.97
var enemy_times_kill: float = base_interval
var _spawn_accum: float = 0.0

@export var enemy_scene: PackedScene

func _physics_process(delta: float) -> void:
	if Global._is_game_over: 
		return
	enemy_times_kill = maxf(min_interval, base_interval * pow(decay_per_kill, float(max(Global.total_kills, 0))))
	
	_spawn_accum += delta
	
	if _spawn_accum >= enemy_times_kill:
		_spawn_accum -= enemy_times_kill
		spawn()

func spawn() -> void:
	var randomly_chosen_marker: Marker2D = [marker_1, marker_2,marker_3,marker_3,marker_4,marker_5,marker_6,marker_7,marker_8].pick_random()
	var enemy = enemy_scene.instantiate() as Node2D
	enemy.global_position = randomly_chosen_marker.global_position
	enemy_cooldown.start()
	get_tree().current_scene.add_child(enemy)
