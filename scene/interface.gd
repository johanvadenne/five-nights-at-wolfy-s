extends Control

signal camera_selected(camera_id: int)

func _pressed(camera_id):
	camera_selected.emit(camera_id)
	print(camera_id)
