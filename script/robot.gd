extends Node3D

@export var Marker: Marker3D
@export var wait_timer_mouve := 0.5
@export var wait_timer_attack := 0.5
@export var nbr_max_wait_trip_moovement = 3
@export var nbr_max_wait_trip_attack = 3
@export var nbr_max_etat_mouvement = 2
@export var probability_chage_etat = 0.5
@export var probability_moove = 0.5

@onready var mrk_scene: Marker3D = $"../Node3D_TeleportationPoint/Scene"
@onready var mrk_salle_de_jeu: Marker3D = $"../Node3D_TeleportationPoint/SDJ"
@onready var mrk_salle_a_manger: Marker3D = $"../Node3D_TeleportationPoint/SAM"
@onready var mrk_entree: Marker3D = $"../Node3D_TeleportationPoint/Entree"
@onready var mrk_chambre_froide: Marker3D = $"../Node3D_TeleportationPoint/CF"
@onready var mrk_cuisine: Marker3D = $"../Node3D_TeleportationPoint/Cuisine"
@onready var mrk_couloir_1: Marker3D = $"../Node3D_TeleportationPoint/C1"
@onready var mrk_couloir_2: Marker3D = $"../Node3D_TeleportationPoint/C2"
@onready var mrk_porte_droite: Marker3D = $"../Node3D_TeleportationPoint/PD"
@onready var mrk_porte_gauche: Marker3D = $"../Node3D_TeleportationPoint/PG"

@onready var n3d_porte_gauche: Node3D = $"../Left_Door"
@onready var n3d_porte_droite: Node3D = $"../Right_Door"

# chemin
@onready var paths := { "Markers": {
	mrk_scene : [mrk_salle_de_jeu, mrk_salle_a_manger, mrk_entree], 
	mrk_salle_de_jeu : [mrk_salle_a_manger], 
	mrk_salle_a_manger : [mrk_scene, mrk_salle_de_jeu, mrk_entree, mrk_cuisine, mrk_couloir_1], 
	mrk_entree : [mrk_scene, mrk_salle_a_manger], 
	mrk_chambre_froide : [mrk_cuisine], 
	mrk_cuisine : [mrk_salle_a_manger, mrk_chambre_froide, mrk_couloir_1], 
	mrk_couloir_1 : [mrk_salle_a_manger, mrk_cuisine, mrk_couloir_2, mrk_porte_gauche], 
	mrk_couloir_2 : [mrk_couloir_1, mrk_porte_droite], 
	mrk_porte_droite : [mrk_couloir_2], 
	mrk_porte_gauche : [mrk_couloir_1]
	}
}
@onready var marker_door := {
	mrk_porte_gauche : n3d_porte_gauche,
	mrk_porte_droite : n3d_porte_droite
}

@onready var objectif_marker: Array[Marker3D] = [mrk_porte_droite, mrk_porte_gauche]
@onready var objectif_mouvement_marker: Array[Marker3D] = [mrk_scene, mrk_salle_de_jeu, mrk_salle_a_manger, mrk_entree, mrk_chambre_froide, mrk_cuisine]
@onready var marker_attack: Marker3D = $"../Node3D_TeleportationPoint/BDS"
@onready var timer_mouvement: Timer = $Timer_Mouvement
@onready var timer_attack: Timer = $Timer_Attack

var path_choose: Array
var trip := 0
var nbr_etat := 0
enum type_etat {NEUTRE, ATTACK, MOUVEMENT}
var etat: type_etat

func _ready() -> void:
	timer_mouvement.wait_time = wait_timer_mouve
	timer_attack.wait_time = wait_timer_attack
	timer_mouvement.start()
	timer_attack.stop()
	
	etat = type_etat.ATTACK
	
	if probability_moove > 1.0: # 1.0 = 100%
		probability_moove=1.0
		
	init_placement_robot()
	choose_moovement_and_generate_paths()


func init_placement_robot():
	Marker = mrk_scene
	global_position = Marker.global_position


func _on_timer_mouvement_timeout() -> void:
	
	if is_behind_a_door() and etat == type_etat.ATTACK:
		timer_mouvement.stop()
		timer_attack.start()
	elif probability_moovement():
		moove_robot()

func moove_robot():
	var point: Marker3D = null
	
	for i in path_choose.size():
		
		if i == path_choose.size()-1:
			change_etat()
			choose_moovement_and_generate_paths()
			return
		elif path_choose[i] == Marker:
			point = path_choose[i+1]
			break
	
	global_position = point.global_position
	rotation = point.rotation
	Marker = point

func change_etat():
	if nbr_etat < nbr_max_etat_mouvement and randf() > probability_chage_etat and etat == type_etat.MOUVEMENT:
		nbr_etat+=1
	else:
		etat = type_etat.ATTACK
		nbr_etat=0

func is_behind_a_door() -> bool:
	return marker_door.has(Marker)
		

# la probabilité que le robot se déplace
func probability_moovement() -> bool:
	if trip < nbr_max_wait_trip_moovement and randf() < probability_moove:
		trip += 1
		return false
	else:
		trip = 0
		return true

func choose_moovement_and_generate_paths():
	
	var all_paths
	
	match etat:
		type_etat.NEUTRE:
			return
		type_etat.ATTACK:
			all_paths = generate_paths(Marker,objectif_marker.pick_random(),[Marker])
		type_etat.MOUVEMENT:
			var temp_objectif_mouvement_marker := objectif_mouvement_marker.duplicate(true)
			temp_objectif_mouvement_marker.erase(Marker)
			all_paths = generate_paths(Marker,temp_objectif_mouvement_marker.pick_random(),[Marker])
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
	
	for next in paths["Markers"][current]:
		if visited.has(next):
			continue
	
		var new_visited := visited.duplicate()
		new_visited.append(next)
		
		for sub_path in generate_paths(next, target, new_visited):
			results.append([current] + sub_path)
		
	return results

func _on_timer_attack_timeout() -> void:
	
	if attack():
		if get_door().Open:
			global_position = marker_attack.global_position
			rotation = marker_attack.rotation
			Marker = marker_attack
			timer_attack.stop()
		else:
			etat = type_etat.MOUVEMENT
			choose_moovement_and_generate_paths()
			timer_mouvement.start()
			timer_attack.stop()
			

func attack():
	
	if trip < nbr_max_wait_trip_moovement and randf() < probability_moove:
		trip += 1
		return false
	else:
		trip = 0
		return true

func get_door() -> Node3D:
	return marker_door[Marker]
