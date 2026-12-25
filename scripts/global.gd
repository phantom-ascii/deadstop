extends Node

var total_kills: int = 0
var kills: int = 0
var _is_game_over = true
var dollars: float = 0

@export var upgrade_sfx: AudioStream

@export var enemy_bullet_speed = 50

@export var max_slowness = 1
@export var slowness_regen = 0.3
@export var start_lives = 1
@export var fire_cooldown = 0.8
@export var bullet_speed = 1000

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
 
@export var insuffiecient_sfx: AudioStream
func not_enough_money():
	Global.play_sfx(insuffiecient_sfx)
	print("bro is poor")

func _on_max_slowness_button_pressed() -> void:
	if Global.dollars >= max_slowness_cost:
		play_sfx(upgrade_sfx)
		Global.dollars -= max_slowness_cost
		Global.max_slowness += 1
		max_slowness_var.text = String.num(Global.max_slowness, 0) + " Seconds"
		max_slowness_cost *= 1.3
		max_slowness_dollars.text = "$" + String.num(max_slowness_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()

@export var intro_sfx: AudioStream
func _ready() -> void:
	play_sfx(intro_sfx, 1, 1)

func _on_slowness_regen_button_pressed() -> void:
	if Global.dollars >= slowness_regen_cost:
		play_sfx(upgrade_sfx)
		Global.dollars -= slowness_regen_cost
		Global.slowness_regen += 0.1
		slowness_regen_var.text = String.num(Global.slowness_regen, 0) + " Per Second"
		slowness_regen_cost *= 1.3
		slowness_regen_dollars.text = "$" + String.num(slowness_regen_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()

func _on_start_lives_button_pressed() -> void:
	if Global.dollars >= start_lives_cost:
		play_sfx(upgrade_sfx)
		Global.dollars -= start_lives_cost
		Global.start_lives += 1
		start_lives_var.text = String.num(Global.start_lives, 0) + " Lives"
		start_lives_cost *= 1.3
		start_lives_dollars.text = "$" + String.num(start_lives_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()

func _on_fire_cooldown_button_pressed() -> void:
	if Global.dollars >= fire_cooldown_cost:
		play_sfx(upgrade_sfx)
		Global.dollars -= fire_cooldown_cost
		Global.fire_cooldown -= 0.3 
		fire_cooldown_var.text = "1 Bullet Per " + String.num(Global.fire_cooldown, 0) + "s"
		fire_cooldown_cost *= 1.3
		fire_cooldown_dollars.text = "$" + String.num(fire_cooldown_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()

func _on_bullet_speed_button_pressed() -> void:
	if Global.dollars >= bullet_speed_cost:
		play_sfx(upgrade_sfx)
		Global.dollars -= bullet_speed_cost
		Global.bullet_speed += 400
		bullet_speed_var.text = "Speed = " + String.num(Global.bullet_speed, 0)
		bullet_speed_cost *= 1.3
		bullet_speed_dollars.text = "$" + String.num(bullet_speed_cost, 0)
		dollars_label_upgrade_menu.text = "$" + String.num(Global.dollars, 2)
	else:
		not_enough_money()


func play_sfx(stream: AudioStream, pitch_min := 0.9, pitch_max := 1.1) -> void:
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.pitch_scale = randf_range(pitch_min, pitch_max)
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
