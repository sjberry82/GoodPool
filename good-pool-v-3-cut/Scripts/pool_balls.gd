extends Node3D

signal stopped

signal ball_fell_off(ball: RigidBody3D) # Optional: connect to Game._on_pocket_body_entered

@export var linear_stop_threshold: float = 0.04
@export var angular_stop_threshold: float = 1.4

var is_moving: bool = false
var turn_grace_timer: float = 0.0

func start_turn() -> void:
	is_moving = true
	turn_grace_timer = 0.5 # Give cue ball a full 0.5s to travel down the table and hit the rack

func _physics_process(delta: float) -> void:
	var any_moving := false

	for child in get_children():
		if child is RigidBody3D and child.visible:
			var ball := child as RigidBody3D
			
			# Failsafe: if a ball falls off the table or tunnels past a pocket Area3D
			if ball.global_position.y < 0.5:
				ball.hide()
				ball.freeze = true
				ball.linear_velocity = Vector3.ZERO
				ball.angular_velocity = Vector3.ZERO
				ball.get_node("CollisionShape3D").set_deferred("disabled", true)
				ball_fell_off.emit(ball)
				continue

			# Always keep balls from hopping upward off the table
			if ball.linear_velocity.y > 0.0:
				ball.linear_velocity.y = 0.0

			var speed: float = ball.linear_velocity.length()
			var spin: float = ball.angular_velocity.length()

			if speed > linear_stop_threshold or spin > angular_stop_threshold:
				any_moving = true
				# Constant felt rolling resistance applied at ALL speeds so shots finish in ~3-5s
				ball.linear_velocity = ball.linear_velocity.move_toward(Vector3.ZERO, 0.45 * delta)
				ball.angular_velocity = ball.angular_velocity.move_toward(Vector3.ZERO, 10.0 * delta)
			else:
				ball.linear_velocity = Vector3.ZERO
				ball.angular_velocity = Vector3.ZERO

	if not is_moving:
		return

	if turn_grace_timer > 0.0:
		turn_grace_timer -= delta
		return

	if not any_moving:
		is_moving = false
		stopped.emit()
