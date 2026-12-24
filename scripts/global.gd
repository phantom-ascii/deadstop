extends Node

var kills: int = 0
var _is_game_over = true

var dollars: float = 0

@export var max_slowness = 1
@export var slowness_regen = 0.3
@export var start_lives = 2
@export var fire_cooldown = 2
@export var bullet_speed = 400

@onready var max_slowness_button: Button = %max_slowness_button
@onready var max_slowness_var: Label = %max_slowness_varible
@onready var max_slowness_dollars: Label = %max_slowness_dollars
@onready var max_slowness_cost: float = 5 

@onready var slowness_regen_button: Button = %slowness_regen_button
@onready var slowness_regen_var: Label = %slowness_regen_varible
@onready var slowness_regen_dollars: Label = %slowness_regen_dollars
@onready var slowness_regen_cost: float = 7 

@onready var start_lives_button: Button = %start_lives_button
@onready var start_lives_var: Label = %start_lives_varible
@onready var start_lives_dollars: Label = %start_lives_dollars
@onready var start_lives_cost: float = 10 

@onready var fire_cooldown_button: Button = %fire_cooldown_button
@onready var fire_cooldown_var: Label = %fire_cooldown_varible
@onready var fire_cooldown_dollars: Label = %fire_cooldown_dollars
@onready var fire_cooldown_cost: float = 4 

@onready var bullet_speed_button: Button = %bullet_speed_button
@onready var bullet_speed_var: Label = %bullet_speed_varible
@onready var bullet_speed_dollars: Label = %bullet_speed_dollars
@onready var bullet_speed_cost: float = 7

@onready var dollars_label_upgrade_menu: Label = %dollas
 

func not_enough_money():
	print("bro is poor")

func _on_max_slowness_button_pressed() -> void:
	if Global.dollars >= max_slowness_cost:
		Global.dollars -= max_slowness_cost
		print(Global.dollars)
		Global.max_slowness += 1
		max_slowness_var.text = String.num(Global.max_slowness, 0) + " Seconds"
		max_slowness_cost *= 1.1
		max_slowness_dollars.text = "$" + String.num(max_slowness_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()
