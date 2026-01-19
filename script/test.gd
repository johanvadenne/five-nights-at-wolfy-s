extends Node3D

@onready var debug_mesh := ImmediateMesh.new()
@onready var debug_instance := MeshInstance3D.new()


@onready var mesh_instance_3d: MeshInstance3D = $"../MeshInstance3D"

@onready var sub_viewport: SubViewport = $"../SubViewport"

func _ready():
	debug_instance.mesh = debug_mesh
	add_child(debug_instance)


func _on_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	var mouse3D = mesh_instance_3d.global_transform.affine_inverse() * event_position
	var calculate2DPosition = Vector2(mouse3D.x, mouse3D.z)

	var planeSize = mesh_instance_3d.mesh.size
	calculate2DPosition += planeSize / 2
	calculate2DPosition /= planeSize
	
	var mouse2D = calculate2DPosition * Vector2(sub_viewport.size)
	
	event.position = mouse2D

	sub_viewport.push_input(event)

func _on_button_pressed() -> void:
	print("bip") # Replace with function body.
