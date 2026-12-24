extends CharacterBody2D
class_name Player


@onready var player_camera: Camera2D = %player_camera
@export var zoom_speed := 5.0
@export var slow_zoomed_camera := Vector2(1.2, 1.2)

#for the slowdown function thing
@onready var slow_label: Label = %"Slow Down Label"
@onready var per_sec: Timer = %slow_cooldown_per_secs
@export var max_slow_points := 3.0
@export var slow_points: float = 0.0
@export var _slow_tick_accum: float = 0.0
@export var slowness_regen: float = 0.8

@export var start_lives = 3
var lives: float = start_lives
@onready var lives_label: Label = %"Lives Label"

#timer
@export var main_timer: float = 60.00
@onready var timer_sub: Timer = %hundreth_main_timer #not rly a hundreth but i cba changing the name icl.. sry
@onready var timer_left_label: Label =  %"Time Left Label"

#movement
@export var speed: float = 200
@export var accelaration: float = 900
@export var decelaration: float = 900

@onready var game_over_canvas: CanvasLayer = %game_over_canvas
@onready var kills_label: Label = %Foreground_Kills

@onready var foreground: CanvasLayer = %Foreground

@onready var main_menu_canvas: CanvasLayer = %main_menu
@onready var menu_start: Button = %start_main_menu_button

var _was_slowing: bool = false

func _physics_process(delta: float) -> void:
	kills_label.text = String.num(Global.kills, 0) + " Kills."
	
	if Global._is_game_over == false:
		var direction = Input.get_vector("left", "right", "up", "down")
		var target_position: Vector2 = direction * speed #for the sliding movement effect
		
		if direction == Vector2.ZERO:
			velocity = velocity.move_toward(Vector2.ZERO, decelaration * delta)
		else:
			velocity = velocity.move_toward(target_position, accelaration * delta)
		move_and_slide()
		
		lives_label.text = "X" + String.num(lives, 0)
		
		
		#slow down code
		var scale := maxf(Engine.time_scale, 0.0001)
		var real_delta := delta / scale
		var slow_input := Input.is_action_pressed("slow_down") and slow_points > 0.0

		if slow_input != _was_slowing:
			_slow_tick_accum = 0.0
			_was_slowing = slow_input
		
		slow_label.text = "Slow Down" + " Seconds Left: " + String.num(slow_points, 0)
		var zoom_t := 1.0 - exp(-zoom_speed * real_delta)
		
		if slow_input:
			player_camera.zoom = player_camera.zoom.lerp(slow_zoomed_camera, zoom_t)
			Engine.time_scale = 0.5
			_slow_tick_accum += real_delta
			
			if _slow_tick_accum >= 1.0:
				_slow_tick_accum -= 1.0
				slow_points = maxf(0.0, slow_points - 1.0)
		else:
			Engine.time_scale = 1.0
			_slow_tick_accum += real_delta
			player_camera.zoom = player_camera.zoom.lerp(Vector2(1, 1), zoom_t)
			
			if _slow_tick_accum >= 1.0:
				_slow_tick_accum -= 1.0
				slow_points = minf(max_slow_points, slow_points + slowness_regen)


func _process(delta: float) -> void:
	if Global._is_game_over == false:
		var scale := maxf(Engine.time_scale, 0.0001)
		var real_delta := delta / scale

		main_timer = maxf(0.0, main_timer - real_delta)
		timer_left_label.text = String.num(main_timer, 1)

		if main_timer <= 0.0:
			game_over()


func game_over():
	if Global._is_game_over == false :
		Global._is_game_over = true
		Engine.time_scale = 1.0
		player_camera.zoom = Vector2(1, 1)
		set_physics_process(false)
		
		foreground.visible = false
		
		var game_over_stats: Label = %game_over_stats
		game_over_canvas.visible = true
		game_over_stats.text = String.num(Global.kills, 0) + " Kills."
		return


func life_restart():
	lives -= 1
	get_tree().call_group("enemies", "queue_free")
	if lives <= 0:
		game_over()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Enemy:
		life_restart()
		print("touching an enemy")

func restart():
	Global.kills = 0
	_slow_tick_accum = 0.0
	_was_slowing = false
	main_timer = 60
	set_physics_process(true)
	lives = start_lives
	game_over_canvas.visible = false
	Global._is_game_over = false
	foreground.visible = true
	main_menu_canvas.visible = false

func main_menu():
	Global._is_game_over = true
	main_menu_canvas.visible = true
	foreground.visible = false 
	game_over_canvas.visible = false

func _on_restart_game_over_button_pressed() -> void:
	restart()


func _on_mainmenu_game_over_button_pressed() -> void:
	main_menu()


func _on_start_main_menu_button_pressed() -> void:
	restart()
