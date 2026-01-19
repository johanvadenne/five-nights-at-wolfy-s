extends StaticBody3D

@onready var mesh_instance_3d: MeshInstance3D = $"../MeshInstance3D"
@onready var sub_viewport: SubViewport = $"../SubViewport"

signal tab_intercation(camera_id: int)

func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	tab_intercation.emit(camera, event, event_position, normal, shape_idx)
