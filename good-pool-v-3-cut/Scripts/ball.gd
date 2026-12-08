extends RigidBody3D
class_name Ball

signal stopped(ball: RigidBody3D)

@export var stop_threshold: float = 0.008
@export var angular_stop_threshold: float = 0.25

var is_moving: bool = false
var _grace_timer: float = 0.0

func start_turn() -> void:
	is_moving = true
	_grace_timer = 0.15

func _physics_process(delta: float) -> void:
	# Always keep balls from hopping upward off the table
	if linear_velocity.y > 0.0:
		linear_velocity.y = 0.0

	var speed: float = linear_velocity.length()
	var spin: float = angular_velocity.length()
	var moving_now: bool = speed > stop_threshold or spin > angular_stop_threshold

	if moving_now:
		linear_velocity = linear_velocity.move_toward(Vector3.ZERO, 0.45 * delta)
		angular_velocity = angular_velocity.move_toward(Vector3.ZERO, 10.0 * delta)
		is_moving = true

	if _grace_timer > 0.0:
		_grace_timer -= delta
		return

	if not moving_now and is_moving:
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO
		is_moving = false
		stopped.emit(self)
