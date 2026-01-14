extends Node3D

@export var zone_camera_left_right := 4
@export var max_rotation := 0.5
@export var rotation_speed := 1.0
@export var zone_diplay_camera := 10

@export var move_position_camera_pad_display_y := 1

var rotate_camera_bool: bool = true
var display_camera_pad_bool: bool = false

@onready var camera3d_player: Camera3D = $Camera3D_player
@onready var camerapad: Node3D = $Camera3D_player

func _ready():
	camerapad.set_position(Vector3(0,-1,-0.537))
	pass

func _process(delta):
	rotate_camera(delta)
	display_camera()

func rotate_camera(delta):
	
	if !rotate_camera_bool:
		pass
	
	# init
	var mouse_pos = get_viewport().get_mouse_position().x
	var camera_size = get_viewport().get_visible_rect().size.x
	var zone = camera_size/zone_camera_left_right
	var direction = 0.0
	
	# Est ce que la souris est dans la zone gauche ou droite
	if mouse_pos < zone:
		direction = 1.0
		# print("GAUCHE - POSITION CAMERA: ", camera3d_player.rotation)
	elif mouse_pos > camera_size-zone:
		direction = -1.0
		# print("DROITE - POSITION CAMERA: ", camera3d_player.rotation)
	
	# appliquer le mouvement de la camera
	var new_rotation = camera3d_player.rotation.y + direction * rotation_speed * delta
	camera3d_player.rotation.y = clamp(new_rotation, -max_rotation, max_rotation)

func display_camera():
	var mouse_pos = get_viewport().get_mouse_position().y
	var camera_size = get_viewport().get_visible_rect().size.y
	var zone = camera_size/zone_diplay_camera
	var mouse_out
	
	if mouse_pos < zone:
		if display_camera_pad_bool:
			display_camera_pad_bool != display_camera_pad_bool
			camerapad.position.y += move_position_camera_pad_display_y
			rotate_camera_bool = false
			print("AFFICHE LA TABLETTE")
		else:
			display_camera_pad_bool != display_camera_pad_bool
			camerapad.position.y += move_position_camera_pad_display_y
			rotate_camera_bool = true
			print("RETIRE LA TABLETTE")
	else
