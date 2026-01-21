extends Node3D

@export var zone_camera_left_right := 4
@export var max_rotation := 0.35
@export var rotation_speed := 1.0
@export var zone_display_camera := 10
@export var move_pos_pad_display_y := 1
@export var move_speed_pad_display_y := 15
@export var on_ready_id_camera_actif := 0
@export var degre_celcus_chambre_froide := -12

@export var drain_battery_per_second_defaut := 0.2
@export var drain_battery_per_second_camera := 0.2
@export var drain_battery_per_second_porte := 0.2
@export var drain_energy_total := 0.0
@export var range_desactive_light := 1.0

@onready var battery: ProgressBar= $UI_Battery/Battery
@onready var camera3d_player: Camera3D = $Camera3D_player
@onready var pad: Node3D = $Camera3D_player/Tablette
@onready var ecran_camera: MeshInstance3D = $Camera3D_player/Tablette/Ecran_Camera
@onready var subviewport: SubViewport = $SubViewport
@onready var interface: Control = $SubViewport/UI_Camera
@onready var node3d_teleportation_point := $Node3D_TeleportationPoint
@onready var plafond := $restaurant/Plafond
@onready var light_Desktop := $LightDesktop
@onready var label_degre := $Node3D/affiche_degre/SubViewport/Degre
@onready var robot_1 := $robot_1


# activation de fonction
var func_rotate_camera_bool: bool = true

# Caméra
@onready var cameras := [
	$SubViewport/Camera3D_CAM1, 
	$SubViewport/Camera3D_CAM2, 
	$SubViewport/Camera3D_CAM3, 
	$SubViewport/Camera3D_CAM4, 
	$SubViewport/Camera3D_CAM5, 
	$SubViewport/Camera3D_CAM6, 
	$SubViewport/Camera3D_CAM7, 
	$SubViewport/Camera3D_CAM8, 
	$SubViewport/Camera3D_CAM9, 
	$SubViewport/Camera3D_CAM10
]


# autre
var zone_active_display_camera: bool = true
var pad_is_visible: bool = false
var pad_pos_y := -1.0
enum click_button {UP, DOWN, NEUTRE}

func _ready():
	interface.camera_selected.connect(_on_camera_selected)
	robot_1.change_temp.connect(robot_change_temperature)
	init_pad()
	plafond.visible = true
	battery.value = 100
	update_affiche_degre()
	
	# init des caméras
	for camera: Camera3D in cameras:
		camera.current = false
	cameras[on_ready_id_camera_actif].current = true
	
	shutdown_light_camera()
	
	pass

func _process(delta):
	rotate_camera(delta)
	display_camera()
	init(delta)
	calcul_battery(delta)
	

func init_pad():
	pad.set_position(Vector3(0,-1,-0.5)) # position tablette
	pad.tab_intercation.connect(_on_input_event_tab)
	var new_mat: StandardMaterial3D = StandardMaterial3D.new()
	var viewport_texture := subviewport.get_texture()
	new_mat.albedo_texture = viewport_texture
	new_mat.flags_unshaded = true
	ecran_camera.set_surface_override_material(0, new_mat)



func calcul_battery(delta: float):
	var drain_energy_calcul: float = (drain_battery_per_second_defaut + drain_energy_total)*delta
	battery.value -= max(drain_energy_calcul,0.0)
	
	if battery.value <= 0.0:
		shutdown_light_camera()
		desactive_pad()
		light_Desktop.omni_range -= 10.0 * delta
		light_Desktop.omni_range = max(light_Desktop.omni_range, 1.0)

	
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
	
	if battery.value <= 0.0:
		return
	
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
		drain_energy_total += drain_battery_per_second_camera
	else:
		pad_pos_y -= move_pos_pad_display_y
		drain_energy_total -= drain_battery_per_second_camera

	pad_is_visible = !pad_is_visible

func desactive_pad():
	if pad_is_visible:
		pad_pos_y -= move_pos_pad_display_y
	pad_is_visible = false

func _on_camera_selected(id: int):
	shutdown_light_camera()
	for cam in cameras:
		cam.current = false
	cameras[id].current = true
	var light : OmniLight3D = cameras[id].get_child(0)
	light.visible = true

func shutdown_light_camera():
	# init des caméras
	for camera: Camera3D in cameras:
		var light : OmniLight3D = camera.get_child(0)
		light.visible = false

func _on_input_event_tab(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	var mouse3D = ecran_camera.global_transform.affine_inverse() * event_position
	var calculate2DPosition = Vector2(mouse3D.x, mouse3D.z)

	var planeSize = ecran_camera.mesh.size
	calculate2DPosition += planeSize / 2
	calculate2DPosition /= planeSize
	
	var mouse2D = calculate2DPosition * Vector2(subviewport.size)
	
	event.position = mouse2D
	subviewport.push_input(event)


func _input_event_down_degre(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		update_affiche_degre(click_button.DOWN)


func _input_event_up_degre(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		update_affiche_degre(click_button.UP)

func robot_change_temperature(step: int):
	degre_celcus_chambre_froide+=step
	update_affiche_degre()

func update_affiche_degre(action: click_button = click_button.NEUTRE):
	if action == click_button.UP:
		degre_celcus_chambre_froide+=1
	elif action == click_button.DOWN:
		degre_celcus_chambre_froide-=1
	label_degre.text = str(degre_celcus_chambre_froide) + "°"
