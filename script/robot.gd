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

func _ready() -> void:
	init_placement_robot()

func init_placement_robot():
	Marker = $"../Node3D_TeleportationPoint/Scene"
	global_position = Marker.global_position


func _on_timer_timeout() -> void:
	var point: Marker3D = paths["Markers"][Marker].pick_random()
	
	global_position = point.global_position
	Marker = point
