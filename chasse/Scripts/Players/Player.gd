extends Node3D

const SPEED = 8.0
var target = Vector3.ZERO

#Camera position.
const CameraPosition := Vector3(0, 20, 15)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	target = self.position


#If the client is the player, move it.
func _physics_process(delta: float) -> void:
	if is_multiplayer_authority():
		position = position.move_toward(target, SPEED * delta)
		get_viewport().get_camera_3d().global_position = global_position + CameraPosition

#If the client is the player, take the projection of the mouse for the destination direction.
func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_LEFT):
		var camera := get_viewport().get_camera_3d()
		var point = Plane(Vector3.UP, 0).intersects_ray(
			camera.project_ray_origin(event.position),
			camera.project_ray_normal(event.position))
		if point != null:
			target = point
