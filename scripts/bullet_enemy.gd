extends Node2D
class_name Enemy_Bullet

@export var speed = Global.enemy_bullet_speed
@onready var suicide_timer: Timer = %"Suicide Timer"
@export var death_date: float = 5

func _ready() -> void:
	suicide_timer.start(death_date)

func _physics_process(delta: float) -> void:
	speed = Global.bullet_speed
	
	if Global._is_game_over :
		return
	
	position += transform.x * speed * delta
	
	if suicide_timer.is_stopped():
		queue_free()
