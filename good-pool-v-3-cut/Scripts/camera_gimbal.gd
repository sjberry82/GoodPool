extends Node3D

@export var cam_speed: float = PI / 2
@export var zoom_speed: float = 0.1
@export var min_zoom: float = 0.5
@export var max_zoom: float = 4.0

@export var zoom: float = 1.75

func _input(event):
	if event.is_action_pressed("cam_zoom_in"):
		zoom -= zoom_speed
	if event.is_action_pressed("cam_zoom_out"):
		zoom += zoom_speed
		
func _process(delta):
	zoom = clamp(zoom, min_zoom, max_zoom)
	$GimbalInner/Camera3D.position.z = lerp($GimbalInner/Camera3D.position.z, zoom, 9.0 * delta)
	var y = Input.get_axis("cam_left", "cam_right")
	rotate_y(y * cam_speed * delta)
	var x = Input.get_axis("cam_up", "cam_down")
	$GimbalInner.rotate_x(x * cam_speed * delta)
	# Sets the rotation on the x
	$GimbalInner.rotation.x = clamp($GimbalInner.rotation.x, -PI / 2, -0.5)
