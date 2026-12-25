extends Node2D


@export var bullet_scene: PackedScene
@onready var muzzle: Marker2D = %Muzzle
@onready var fire_cooldown = %fire_cooldown #the actual timer
var global_fire_cooldown = Global.fire_cooldown # the time i set the timer

func _ready() -> void:
	fire_cooldown.start(global_fire_cooldown)

func _process(delta: float) -> void:
	global_fire_cooldown = Global.fire_cooldown
	
	if Global._is_game_over :
		return
	look_at(get_global_mouse_position())
	if Input.is_action_just_pressed("shoot") and fire_cooldown.is_stopped():
		shoot()

@export var shoot_sfx: AudioStream
func shoot() -> void:
	if bullet_scene == null:
		return
	
	Global.play_sfx(shoot_sfx, 1, 1.2)
	
	var bullet = bullet_scene.instantiate() as Node2D
	bullet.global_position = muzzle.global_position
	bullet.global_rotation = muzzle.global_rotation
	get_tree().current_scene.add_child(bullet)
	
	fire_cooldown.start(global_fire_cooldown)
