extends Node3D

@onready var left_door := $"../Left_Door"
@onready var right_door := $"../Right_Door"
@export var move_pos_door_open_y := 2.1
@export var move_speed := 6.0
@export var Open: bool = true
var target_y := 2.1

func _ready():
	left_door.position.y = move_pos_door_open_y
	right_door.position.y = move_pos_door_open_y
	pass

func _on_static_body_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event.is_pressed():
		if Open:
			target_y = 0
		else:
			target_y = move_pos_door_open_y
		Open = !Open

func _process(delta):
	position.y = lerp(position.y, target_y, move_speed * delta)
	position = position
