extends CanvasLayer

@export var arrow_scene: PackedScene
@export var margin: float = 28.0
var arrows: Array[Node2D] = []

func _ready() -> void:
	for i in range(16):
		var a = arrow_scene.instantiate() as Node2D
		a.visible = false
		add_child(a)
		arrows.append(a)

func _process(_delta: float) -> void:
	if Global._is_game_over:
		for a in arrows:
			a.visible = false
		return

	var cam := get_viewport().get_camera_2d()
	if cam == null:
		return

	var vp := get_viewport().get_visible_rect().size
	var center := vp * 0.5
	var enemies := get_tree().get_nodes_in_group("enemies")
	var i := 0

	for e in enemies:
		if i >= arrows.size():
			break
		var enemy := e as Node2D
		if not is_instance_valid(enemy):
			continue

		var rel := (enemy.global_position - cam.global_position) * cam.zoom
		var screen_pos := center + rel

		if screen_pos.x >= margin and screen_pos.x <= vp.x - margin and screen_pos.y >= margin and screen_pos.y <= vp.y - margin:
			continue

		var dir := rel.normalized()
		var max_x := center.x - margin
		var max_y := center.y - margin
		var t_x := max_x / absf(dir.x) if dir.x != 0.0 else 999999.0
		var t_y := max_y / absf(dir.y) if dir.y != 0.0 else 999999.0

		var arrow := arrows[i]
		arrow.global_position = center + dir * minf(t_x, t_y)
		arrow.rotation = dir.angle()
		arrow.visible = true
		i += 1

	while i < arrows.size():
		arrows[i].visible = false
		i += 1
