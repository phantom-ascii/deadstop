extends CharacterBody2D

@onready var fire_cooldown: Timer = %fire_cooldown_fake

func _physics_process(delta: float) -> void:
	look_at(get_global_mouse_position())
