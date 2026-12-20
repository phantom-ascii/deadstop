extends CharacterBody2D

@export var speed: float = 200
@onready var player = %Player

func _physics_process(delta: float) -> void:
	var player_position: Vector2 = player.global_position
	position = position.move_toward(player_position, delta * speed)
	move_and_slide()
