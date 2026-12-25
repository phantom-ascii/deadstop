extends CharacterBody2D
class_name Enemy

@export var death_sfx: AudioStream

@export var speed: float = 200
var player: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		player = get_node_or_null("/root/Main/Player") as Node2D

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

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Bullet or body is Enemy_Bullet:
		Global.play_sfx(death_sfx)
		Global.kills += 1
		Global.total_kills += 1
		Global.dollars += 1
		queue_free()
