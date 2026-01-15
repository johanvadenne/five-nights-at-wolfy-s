extends Node3D

@onready var porte_gauche := $"../Porte_Gauche"
@export var move_pos_door_open_y := 2.1
@export var Open: bool = true

func _ready():
	porte_gauche.position.y = move_pos_door_open_y
	pass

func _on_static_body_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int, porte_arg_0: NodePath) -> void:
	if event.is_pressed():
		if Open:
			porte_gauche.position.y = 0
		else:
			porte_gauche.position.y = move_pos_door_open_y
		Open = !Open
