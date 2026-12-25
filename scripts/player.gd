extends CharacterBody2D
class_name Player

@export var select_sfx: AudioStream

@onready var total_kills_label_main_menu: Label =  %main_menu_total_kills

@onready var player_camera: Camera2D = %player_camera
@export var zoom_speed := 5.0
@export var slow_zoomed_camera := Vector2(1.2, 1.2)

#for the slowdown function thing
@onready var slow_label: Label = %"Slow Down Label"
@onready var per_sec: Timer = %slow_cooldown_per_secs
var max_slow_points: float = Global.max_slowness
@export var slow_points: float = 0.0
@export var _slow_tick_accum: float = 0.0
var slowness_regen: float = Global.slowness_regen

var start_lives: float = Global.start_lives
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

@onready var pause_menu: CanvasLayer =  %pause_menu
@onready var upgrade_canvas: CanvasLayer =  %upgrade


var _was_slowing: bool = false

@export var follow_speed := 10.0
@onready var camera: Camera2D = %player_camera
@onready var player_node: Node2D = %Player

var _menu_cam_target: Vector2 = Vector2(150, 150)
var _menu_cam_timer: float = 0.0

func _pick_menu_cam_target() -> void:
	_menu_cam_target = Vector2(randf_range(-400, 400), randf_range(-400, 400))
	_menu_cam_timer = randf_range(2.5, 4.5)
	

func _ready() -> void:
	%Player.global_position = Vector2(0, 0)
	%player_camera.global_position = Vector2.ZERO
	%Player.visible = false
	menu_active = true

func move_towards_player(delta: float) -> void:
	if not is_instance_valid(camera):
		return

	if menu_active:
		_menu_cam_timer -= delta
		if _menu_cam_timer <= 0.0 or camera.global_position.distance_to(_menu_cam_target) < 16.0:
			_pick_menu_cam_target()
		var menu_weight := 1.0 - exp(-1.5 * delta)
		camera.global_position = camera.global_position.lerp(_menu_cam_target, menu_weight)
		return

	if not is_instance_valid(player_node):
		return

	var weight := 1.0 - exp(-follow_speed * delta)
	camera.global_position = camera.global_position.lerp(player_node.global_position, weight)

func _physics_process(delta: float) -> void:
	
	move_towards_player(delta)
	look_at(get_global_mouse_position())
	slowness_regen = Global.slowness_regen
	max_slow_points = Global.max_slowness
	start_lives = Global.start_lives
	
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
		
		if slow_input and menu_active == false:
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
	get_tree().call_group("bullets", "queue_free")
	get_tree().call_group("enemies", "queue_free")
	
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
		
@export var dead_sfx: AudioStream
@export var life_restart_sfx: AudioStream
func life_restart():
	Global.play_sfx(life_restart_sfx)
	lives -= 1
	get_tree().call_group("enemies", "queue_free")
	if lives <= 0:
		Global.play_sfx(dead_sfx)
		game_over()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is Enemy or body is Enemy_shooting or body is Enemy_Bullet:
		life_restart()
		print("touching an enemy")

func restart():
	menu_active = false
	%Player.visible = true
	get_tree().call_group("bullets", "queue_free")
	get_tree().call_group("enemies", "queue_free")
	
	global_position = Vector2(0, 0)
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


var menu_active := false
func main_menu():
	menu_active = true
	get_tree().call_group("bullets", "queue_free")
	get_tree().call_group("enemies", "queue_free")
	
	%tutorial.visible = false
	
	%Player.global_position = Vector2(0, 0)
	%Player.visible = false
	
	total_kills_label_main_menu.text = "Total Kills: " + String.num(Global.total_kills, 0)
	Global._is_game_over = true
	main_menu_canvas.visible = true
	foreground.visible = false 
	game_over_canvas.visible = false
	pause_menu.visible = false
	upgrade_canvas.visible = false

func _on_start_main_menu_button_pressed() -> void:
	Global.play_sfx(select_sfx)
	restart()


func _on_foreground_pause_pressed() -> void:
	Global.play_sfx(select_sfx)
	var kills_paused_label: Label = %pause_menu_Kills
	var lives_paused_label: Label = %pause_menu_lives
	var time_paused_label: Label = %pause_menu_time_left
	
	Global._is_game_over = true
	pause_menu.visible = true
	
	kills_paused_label.text = String.num(Global.kills, 0 ) + " Kills"
	lives_paused_label.text = String.num(lives, 0) + " Lives Left"
	time_paused_label.text = String.num(main_timer, 1) + "s Left"
	
	foreground.visible = false
	

func _on_pause_menu_unpause_pressed() -> void:
	Global.play_sfx(select_sfx)
	Global._is_game_over = false
	pause_menu.visible = false
	foreground.visible = true

func _on_pause_menu_main_menu_pressed() -> void:
	Global.play_sfx(select_sfx)
	main_menu()

func _on_main_menu_upgrade_pressed() -> void:
	Global.play_sfx(select_sfx)
	var dollars: Label = %dollas
	main_menu_canvas.visible = false
	upgrade_canvas.visible = true
	dollars.text = "$" + String.num(Global.dollars, 2)


func _on_upgrade_back_button_pressed() -> void:
	Global.play_sfx(select_sfx)
	main_menu()


func _on_restart_game_over_button_pressed() -> void:
	Global.play_sfx(select_sfx)
	restart()

func _on_mainmenu_game_over_button_pressed() -> void:
	Global.play_sfx(select_sfx)
	main_menu()


func _on_tutorial_back_btn_pressed() -> void:
	Global.play_sfx(select_sfx)
	main_menu()


func _on_main_menu_tutorial_pressed() -> void:
	Global.play_sfx(select_sfx)
	main_menu_canvas.visible = false
	%tutorial.visible = true
	
