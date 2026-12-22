extends Node2D
class_name Bullet

@export var speed = 600

func _physics_process(delta: float) -> void:
	position += transform.x * speed * delta
