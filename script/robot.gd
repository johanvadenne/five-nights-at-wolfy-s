extends Node3D

@export var Marker: Marker3D

# chemin
@onready var paths := { "Markers": {
	$"../Node3D_TeleportationPoint/Scene" : [$"../Node3D_TeleportationPoint/SDJ", $"../Node3D_TeleportationPoint/SAM", $"../Node3D_TeleportationPoint/Entree"], 
	$"../Node3D_TeleportationPoint/SDJ" : [$"../Node3D_TeleportationPoint/SAM"], 
	$"../Node3D_TeleportationPoint/SAM" : [$"../Node3D_TeleportationPoint/Scene", $"../Node3D_TeleportationPoint/SDJ", $"../Node3D_TeleportationPoint/Entree", $"../Node3D_TeleportationPoint/Cuisine", $"../Node3D_TeleportationPoint/C1"], 
	$"../Node3D_TeleportationPoint/Entree" : [$"../Node3D_TeleportationPoint/Scene", $"../Node3D_TeleportationPoint/SAM"], 
	$"../Node3D_TeleportationPoint/CF" : [$"../Node3D_TeleportationPoint/Cuisine"], 
	$"../Node3D_TeleportationPoint/Cuisine" : [$"../Node3D_TeleportationPoint/SAM", $"../Node3D_TeleportationPoint/CF", $"../Node3D_TeleportationPoint/C1"], 
	$"../Node3D_TeleportationPoint/C1" : [$"../Node3D_TeleportationPoint/SAM", $"../Node3D_TeleportationPoint/Cuisine", $"../Node3D_TeleportationPoint/C2", $"../Node3D_TeleportationPoint/PG"], 
	$"../Node3D_TeleportationPoint/C2" : [$"../Node3D_TeleportationPoint/C1", $"../Node3D_TeleportationPoint/PD"], 
	$"../Node3D_TeleportationPoint/PD" : [$"../Node3D_TeleportationPoint/C2", $"../Node3D_TeleportationPoint/BDS"], 
	$"../Node3D_TeleportationPoint/BDS" : [$"../Node3D_TeleportationPoint/PD", $"../Node3D_TeleportationPoint/PG"], 
	$"../Node3D_TeleportationPoint/PG" : [$"../Node3D_TeleportationPoint/C1", $"../Node3D_TeleportationPoint/BDS"]
	}
}

@onready var objectif_marker: Marker3D = $"../Node3D_TeleportationPoint/BDS"

var path_choose: Array

func _ready() -> void:
	init_placement_robot()
	var all_paths = generate_paths(Marker,objectif_marker,[Marker])
	
	all_paths.sort_custom(func(a, b):
		return a.size() < b.size()
	)
	
	path_choose = all_paths.pick_random()


func init_placement_robot():
	Marker = $"../Node3D_TeleportationPoint/Scene"
	global_position = Marker.global_position


func _on_timer_timeout() -> void:
	
	if Marker == objectif_marker:
		return
	
	var point: Marker3D = null
	
	for i in path_choose.size():
		print(path_choose[i] == $"../Node3D_TeleportationPoint/PG", !$"../Left_Door".Open)
		if (path_choose[i] == $"../Node3D_TeleportationPoint/PG" and !$"../Left_Door".Open) or (path_choose[i] == $"../Node3D_TeleportationPoint/PD" and !$"../Right_Door".Open):
			return
		elif path_choose[i] == Marker:
			point = path_choose[i+1]
			break
	
	global_position = point.global_position
	rotation = point.rotation
	Marker = point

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
