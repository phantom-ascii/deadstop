extends CharacterBody2D
class_name Player

@export var lives: float = 3
@onready var lives_label: Label = %"Lives Label"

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
	
	lives_label.text = "X" + String.num(lives, 0)

func _process(delta: float) -> void:
	if timer_sub.is_stopped() and main_timer > 0:
		main_timer -= 0.1
		timer_sub.start()
	if main_timer < 0:
		main_timer = 0
	
	if main_timer == 0:
		game_over()
	timer_left_label.text = String.num(main_timer, 1)
	

func game_over():
	return

func life_restart():
	lives -= 1
	get_tree().call_group("enemies", "queue_free")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Enemy:
		life_restart()
		print("touching an enemy")
