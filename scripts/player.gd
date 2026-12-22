extends CharacterBody2D
class_name Player

@export var speed: float = 200

@export var accelaration: float = 900
@export var decelaration: float = 900

func _physics_process(delta: float) -> void:
	var direction = Input.get_vector("left", "right", "up", "down")
	var target_position: Vector2 = direction * speed
	
	if direction == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, decelaration * delta)
	else:
		velocity = velocity.move_toward(target_position, accelaration * delta)
	move_and_slide()

func restart():
	return

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Enemy:
		print("touching an enemy")
