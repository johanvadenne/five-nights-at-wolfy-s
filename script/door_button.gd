extends Node3D

@onready var left_door := $"../Left_Door"
@onready var right_door := $"../Right_Door"
@export var move_pos_door_open_y := 2.297
@export var move_speed := 6.0
@export var open: bool = true

@onready var battery: ProgressBar= $"../UI_Battery/Battery"
@onready var restaurant: Node3D = $".."

var target_y := 2.297

func _ready():
	left_door.position.y = move_pos_door_open_y
	right_door.position.y = move_pos_door_open_y
	pass

func _on_static_body_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:

	if event.is_pressed() and battery.value > 0.0:
		if open:
			close_door()
		else:
			open_door()

func _process(delta):
	position.y = lerp(position.y, target_y, move_speed * delta)
	position = position
	if battery.value <= 0.0:
		open_door()

func open_door():
	target_y = move_pos_door_open_y
	restaurant.drain_energy_total -= restaurant.drain_battery_per_second_porte
	open=true

func close_door():
	target_y = 0.042
	restaurant.drain_energy_total += restaurant.drain_battery_per_second_porte
	open=false
