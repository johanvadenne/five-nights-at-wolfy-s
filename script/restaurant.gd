extends Node3D

@export var zone_camera_left_right := 4
@export var max_rotation := 0.35
@export var rotation_speed := 1.0
@export var zone_display_camera := 10
@export var move_pos_pad_display_y := 1
@export var move_speed_pad_display_y := 15
@export var on_ready_id_camera_actif := 0

@onready var camera3d_player: Camera3D = $Camera3D_player
@onready var pad: Node3D = $Camera3D_player/Pad_3D
@onready var sprite3d_camera: Sprite3D = $Camera3D_player/Pad/Sprite3D_Camera
@onready var subviewport: SubViewport = $Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport
@onready var interface: Control = $Interface
@onready var node3d_teleportation_point := $Node3D_TeleportationPoint
@onready var robot_1 := $robot
@onready var plafond := $Plafond



# activation de fonction
var func_rotate_camera_bool: bool = true

# Caméra
@onready var cameras := [
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM1, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM2, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM3, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM4, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM5, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM6, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM7, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM8, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM9, 
	$Camera3D_player/Pad_3D/Sprite3D_Camera/SubViewport/Camera3D_CAM10
]

# chemin
@onready var paths := { "Markers": {
	$Node3D_TeleportationPoint/Scene : [$Node3D_TeleportationPoint/SDJ, $Node3D_TeleportationPoint/SAM, $Node3D_TeleportationPoint/Entree], 
	$Node3D_TeleportationPoint/SDJ : [$Node3D_TeleportationPoint/SAM], 
	$Node3D_TeleportationPoint/SAM : [$Node3D_TeleportationPoint/Scene, $Node3D_TeleportationPoint/SDJ, $Node3D_TeleportationPoint/Entree, $Node3D_TeleportationPoint/Cuisine, $Node3D_TeleportationPoint/C1], 
	$Node3D_TeleportationPoint/Entree : [$Node3D_TeleportationPoint/Scene, $Node3D_TeleportationPoint/SAM], 
	$Node3D_TeleportationPoint/CF : [$Node3D_TeleportationPoint/Cuisine], 
	$Node3D_TeleportationPoint/Cuisine : [$Node3D_TeleportationPoint/SAM, $Node3D_TeleportationPoint/CF, $Node3D_TeleportationPoint/C1], 
	$Node3D_TeleportationPoint/C1 : [$Node3D_TeleportationPoint/SAM, $Node3D_TeleportationPoint/Cuisine, $Node3D_TeleportationPoint/C2, $Node3D_TeleportationPoint/PG], 
	$Node3D_TeleportationPoint/C2 : [$Node3D_TeleportationPoint/C1, $Node3D_TeleportationPoint/PD], 
	$Node3D_TeleportationPoint/PD : [$Node3D_TeleportationPoint/C2, $Node3D_TeleportationPoint/BDS], 
	$Node3D_TeleportationPoint/BDS : [$Node3D_TeleportationPoint/PD, $Node3D_TeleportationPoint/PG], 
	$Node3D_TeleportationPoint/PG : [$Node3D_TeleportationPoint/C1, $Node3D_TeleportationPoint/BDS]
	}
}

# autre
var zone_active_display_camera: bool = true
var pad_is_visible: bool = false
var pad_pos_y := -1.0

func _ready():
	interface.camera_selected.connect(_on_camera_selected)
	pad.set_position(Vector3(0,-1,-0.6)) # position tablette
	init_placement_robot()
	plafond.visible = true
	
	# init des caméras
	for camera: Camera3D in cameras:
		camera.current = false
	cameras[on_ready_id_camera_actif].current = true
	
	pass

func _process(delta):
	rotate_camera(delta)
	display_camera()
	init(delta)

func init(delta):
	# je ne peux pas bouger de gauche à droite si la tablette est activé
	func_rotate_camera_bool = !pad_is_visible
	
	# mouvement de la tablette
	pad.position.y = lerp(pad.position.y, pad_pos_y, move_speed_pad_display_y * delta)

func rotate_camera(delta):
	
	if !func_rotate_camera_bool:
		return
	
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
		# print("DROITE - POSITION CAMERA: ", camera3d_player.rotation)move_position_pad_display_y
	
	# appliquer le mouvement de la camera
	var new_rotation = camera3d_player.rotation.y + direction * rotation_speed * delta
	camera3d_player.rotation.y = clamp(new_rotation, -max_rotation, max_rotation)


func display_camera():
	
	var mouse_y = get_viewport().get_mouse_position().y
	var screen_height = get_viewport().get_visible_rect().size.y
	var trigger_zone = screen_height / zone_display_camera

	if mouse_y <= screen_height - trigger_zone:
		# souris hors zone → on réactive le trigger
		zone_active_display_camera = true
		return

	# souris dans la zone
	if not zone_active_display_camera:
		return

	toggle_pad()
	zone_active_display_camera = false


func toggle_pad():
	if not pad_is_visible:
		pad_pos_y += move_pos_pad_display_y
	else:
		pad_pos_y -= move_pos_pad_display_y

	pad_is_visible = !pad_is_visible
	interface.visible = pad_is_visible
	

func _on_camera_selected(id: int):
	for cam in cameras:
		cam.current = false
	cameras[id].current = true
	print(id)

func init_placement_robot():
	robot_1.Marker = $Node3D_TeleportationPoint/Scene
	robot_1.global_position = robot_1.global_position

func _on_timer_timeout() -> void:
	
	var point: Marker3D = paths["Markers"][robot_1.Marker].pick_random()
	
	robot_1.global_position = point.global_position
	robot_1.Marker = point
