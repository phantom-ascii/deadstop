extends CharacterBody2D
class_name Enemy

@export var speed: float = 200
@onready var player = $/root/Main/Player

func _physics_process(delta: float) -> void:
	if Global._is_game_over :
		return
	var player_position: Vector2 = player.global_position
	position = position.move_toward(player_position, delta * speed)
	move_and_slide()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Bullet:
		Global.kills += 1
		queue_free()
