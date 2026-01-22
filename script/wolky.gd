extends Node3D

@export var current_marker: Marker3D
@export var wait_timer_mouve := 1.0
@export var wait_timer_attack := 1.0
@export var nbr_max_wait_trip_moovement = 3
@export var nbr_max_wait_trip_attack = 3
@export var nbr_max_state_mouvement = 2
@export var probability_change_state = 0.5
@export var probability_moove = 0.5

@onready var mrk_scene: Marker3D = $"../Markers/Scene"
@onready var mrk_salle_de_jeu: Marker3D = $"../Markers/SDJ"
@onready var mrk_salle_a_manger: Marker3D = $"../Markers/SAM"
@onready var mrk_entree: Marker3D = $"../Markers/Entree"
@onready var mrk_local_technique: Marker3D = $"../Markers/LT"
@onready var mrk_cuisine: Marker3D = $"../Markers/Cuisine"
@onready var mrk_wc: Marker3D = $"../Markers/WC"
@onready var mrk_couloir_1: Marker3D = $"../Markers/C1"
@onready var mrk_couloir_2: Marker3D = $"../Markers/C2"
@onready var mrk_porte_droite: Marker3D = $"../Markers/PD"
@onready var mrk_porte_gauche: Marker3D = $"../Markers/PG"

@onready var n3d_porte_gauche: Node3D = $"../../Left_Door"
@onready var n3d_porte_droite: Node3D = $"../../Right_Door"
@onready var polar: Node3D = $"../../Polar"

# chemin
@onready var paths := { "position_marker_robots": {
	mrk_scene : [mrk_salle_de_jeu, mrk_salle_a_manger, mrk_entree], 
	mrk_salle_de_jeu : [mrk_salle_a_manger, mrk_local_technique], 
	mrk_salle_a_manger : [mrk_scene, mrk_salle_de_jeu, mrk_entree, mrk_cuisine, mrk_couloir_1, mrk_wc], 
	mrk_entree : [mrk_scene, mrk_salle_a_manger], 
	mrk_local_technique : [mrk_salle_de_jeu, mrk_couloir_2], 
	mrk_cuisine : [mrk_salle_a_manger, mrk_couloir_1], 
	mrk_wc : [mrk_couloir_2, mrk_salle_a_manger],
	mrk_couloir_1 : [mrk_salle_a_manger, mrk_cuisine, mrk_couloir_2, mrk_porte_gauche], 
	mrk_couloir_2 : [mrk_couloir_1, mrk_porte_droite, mrk_local_technique, mrk_wc], 
	mrk_porte_droite : [mrk_couloir_2], 
	mrk_porte_gauche : [mrk_couloir_1]
	}
}

@onready var position_marker_robot_door := {
	mrk_porte_gauche : n3d_porte_gauche,
	mrk_porte_droite : n3d_porte_droite
}

@onready var objectif_attack_mrk: Array[Marker3D] = [mrk_porte_droite, mrk_porte_gauche]
@onready var objectif_mouvement_mrk: Array[Marker3D] = [mrk_wc, mrk_scene, mrk_salle_de_jeu, mrk_salle_a_manger, mrk_entree, mrk_local_technique, mrk_cuisine]
@onready var mrk_screamer: Marker3D = $"../Markers/BDS"
@onready var timer_mouvement: Timer = $Timer_Mouvement
@onready var timer_attack: Timer = $Timer_Attack

var path_choose: Array = []
var trip := 0
var nbr_same_state := 0
enum type_state {NEUTRE, ATTACK, MOUVEMENT}
var state: type_state

func _ready() -> void:
	polar.eletric_meter_is_break.connect(stop_activity)
	
	state = type_state.ATTACK
	init_timer()
	
	if probability_moove > 1.0:
		probability_moove=1.0
		
	init_placement_robot()
	choose_moovement_and_generate_paths()

func init_timer():
	
	timer_mouvement.wait_time = wait_timer_mouve
	timer_attack.wait_time = wait_timer_attack
	
	if state == type_state.NEUTRE: # passif
		timer_mouvement.stop()
		timer_attack.stop()
	elif state == type_state.ATTACK and is_behind_a_door(): # mode attack
		timer_mouvement.stop()
		timer_attack.start()
	elif [type_state.MOUVEMENT,type_state.ATTACK].has(state): # mode mouvement
		timer_mouvement.start()
		timer_attack.stop()
	else: # passif
		timer_mouvement.stop()
		timer_attack.stop()

func init_placement_robot():
	moove(mrk_scene)


func _on_timer_mouvement_timeout() -> void:
	
	if is_behind_a_door() and state == type_state.ATTACK:
		_on_timer_attack_timeout()
	elif probability_moovement():
		moove_robot()
	
	init_timer()

func moove_robot():
	var futur_moove: Marker3D = null
	
	for i in path_choose.size():
		
		if i == path_choose.size()-1:
			change_state_robot(type_state.NEUTRE, true)
			return
		elif path_choose[i] == current_marker:
			futur_moove = path_choose[i+1]
			break
	moove(futur_moove)


func is_behind_a_door() -> bool:
	return position_marker_robot_door.has(current_marker)
		

# la probabilité que le robot se déplace
func probability_moovement() -> bool:
	if trip < nbr_max_wait_trip_moovement and probability_moove >= randf():
		trip += 1
		return false
	else:
		trip = 0
		return true

func choose_moovement_and_generate_paths():
	
	var all_paths
	
	match state:
		type_state.NEUTRE:
			return
		type_state.ATTACK:
			all_paths = generate_paths(current_marker,objectif_attack_mrk.pick_random(),[current_marker])
		type_state.MOUVEMENT:
			var temp_objectif_mouvement_mrk := objectif_mouvement_mrk.duplicate(true)
			temp_objectif_mouvement_mrk.erase(current_marker)
			all_paths = generate_paths(current_marker,temp_objectif_mouvement_mrk.pick_random(),[current_marker])
		_:
			return
	
	
	all_paths.sort_custom(func(a, b):
		return a.size() < b.size()
	)
	
	path_choose = all_paths.pick_random()

func generate_paths(current: Marker3D,target: Marker3D,visited: Array[Marker3D]):
	var results = []
	
	if current == target:
		return [[current]]
	
	for next in paths["position_marker_robots"][current]:
		if visited.has(next):
			continue
	
		var new_visited := visited.duplicate()
		new_visited.append(next)
		
		for sub_path in generate_paths(next, target, new_visited):
			results.append([current] + sub_path)
		
	return results

func _on_timer_attack_timeout() -> void:
	
	if attack():
		if get_door().open:
			moove(mrk_screamer)
			timer_attack.stop()
		else:
			change_state_robot(type_state.MOUVEMENT)
			init_timer()
			_on_timer_mouvement_timeout()

func change_state_robot(state_param: type_state, random: bool = false):
	
	if random:
		state = random_state()
	else:
		state = state_param
	choose_moovement_and_generate_paths()
	init_timer()

func random_state() -> type_state:
	var return_state: type_state = state
	if nbr_same_state < nbr_max_state_mouvement and probability_change_state >= randf() and state == type_state.MOUVEMENT:
		nbr_same_state+=1
	else:
		return_state = type_state.ATTACK
		nbr_same_state=0
	
	return return_state

func attack():
	
	if trip < nbr_max_wait_trip_moovement and probability_moove >= randf():
		trip += 1
		return false
	else:
		trip = 0
		return true

func get_door() -> Node3D:
	return position_marker_robot_door[current_marker]


func moove(marker: Marker3D):
	global_position = marker.global_position
	rotation = marker.rotation
	current_marker = marker

func stop_activity():
	timer_mouvement.stop()
	timer_attack.stop()
