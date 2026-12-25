extends CharacterBody2D
class_name Enemy_shooting

@export var death_sfx: AudioStream

@export var speed: float = 200
var player: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		player = get_node_or_null("/root/Main/Player") as Node2D
	%enemy_fire_cooldown.start(2)

@onready var player_pos: CharacterBody2D =  %Player
func look_at_player():
	if player == null:
		return
	else:
		look_at(player.global_position)

func _physics_process(delta: float) -> void:
	look_at_player()
	if Global._is_game_over:
		return
	if not is_instance_valid(player):
		return

	position = position.move_toward(player.global_position, delta * speed)
	move_and_slide()


@export var bullet_scene: PackedScene

@export var shoot_sfx: AudioStream

func shoot() -> void:
	var muzzle: Marker2D = [%Marker2D, %Marker2D2].pick_random()
	if bullet_scene == null:
		return
	
	Global.play_sfx(shoot_sfx, 2, 3)
	
	var bullet = bullet_scene.instantiate() as Node2D
	bullet.global_position = muzzle.global_position
	bullet.global_rotation = muzzle.global_rotation
	get_tree().current_scene.add_child(bullet)
	
	var random: float = randf_range(2,4)
	%enemy_fire_cooldown.start(random)

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Bullet or body is Enemy_Bullet:
		Global.play_sfx(death_sfx)
		Global.kills += 1
		Global.total_kills += 1
		Global.dollars += 1
		queue_free()


func _on_enemy_fire_cooldown_timeout() -> void:
	shoot()
