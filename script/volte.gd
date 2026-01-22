extends Node3D

@onready var restaurant: Node3D = $".."
@onready var robot_volte: Node3D = $robot
@onready var timer_activity: Timer = $Timer_activity
@onready var base: Marker3D = $Markers/Base

@onready var cameras: Array[Camera3D] = [
	$"../SubViewport/Camera3D_CAM1", 
	$"../SubViewport/Camera3D_CAM2", 
	$"../SubViewport/Camera3D_CAM3", 
	$"../SubViewport/Camera3D_CAM4", 
	$"../SubViewport/Camera3D_CAM5", 
	$"../SubViewport/Camera3D_CAM6", 
	$"../SubViewport/Camera3D_CAM7", 
	$"../SubViewport/Camera3D_CAM8", 
	$"../SubViewport/Camera3D_CAM9", 
	$"../SubViewport/Camera3D_CAM10",
	$"../SubViewport/Camera3D_CAM11",
]

@export var min_time_out_activity: int = 5
@export var max_time_out_activity: int = 10
@export var time_out_activity: int = 1
@export var min_time_out_break_camera: int = 5
@export var max_time_out_break_camera: int = 10

signal volte_in_activity(in_activity: bool)

var current_marker: Marker3D
var current_camera: Camera3D
var cameras_active: Array[Camera3D]
var attack: bool = false

func _ready() -> void:
	active_volt()
	timer_activity.wait_time = time_out_activity
	cameras_active = cameras.duplicate(true)
	restaurant.player_use_flash.connect(flash_activate_on_camera)
	moove_marker(base)

func wait(duration):  
	await get_tree().create_timer(duration, false, false, true).timeout

func _on_timer_activity_timeout() -> void:
	await wait(randi_range(min_time_out_activity, max_time_out_activity))
	moove_camera(cameras_active.pick_random(), true)
	volte_visible(true)
	attack=true
	volte_in_activity.emit(true)

func volte_visible(is_visible):
	robot_volte.visible = is_visible

func moove_marker(marker: Marker3D):
	robot_volte.global_position = marker.global_position
	robot_volte.rotation = marker.rotation
	current_camera = null
	current_marker = marker
	
func moove_camera(camera: Camera3D, is_visible: bool):
	var z = -camera.global_transform.basis.z * 1
	var y = Vector3(0, -1.3, 0)
	var position_final = camera.global_position + z + y
	robot_volte.global_position = position_final
	robot_volte.rotation = camera.rotation - Vector3(0,0,0)
	current_camera = camera
	current_marker = null
	volte_visible(true)
	
	await wait(randf_range(min_time_out_break_camera, max_time_out_break_camera))
	if attack:
		cameras.erase(current_camera)
		current_camera.visible = false
		volte_in_activity.emit(false)
		active_volt()
	

func flash_activate_on_camera(camera: Camera3D):
	if current_camera == camera:
		volte_visible(false)
		volte_in_activity.emit(false)
		active_volt()
		attack=false

func active_volt():
	timer_activity.start()
