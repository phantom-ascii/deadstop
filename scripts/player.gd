extends CharacterBody2D
class_name Player

@export var main_timer: float = 60.00
@onready var timer_sub: Timer = %hundreth_main_timer
@onready var timer_left_label: Label =  %"Time Left Label"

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

func _process(delta: float) -> void:
	if timer_sub.is_stopped() and main_timer > 0:
		main_timer -= 0.01
		timer_sub.start()
	if main_timer < 0:
		main_timer = 0
	
	timer_left_label.text = String.num(main_timer, 2)

func life_restart():
	return

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Enemy:
		life_restart()
		print("touching an enemy")
