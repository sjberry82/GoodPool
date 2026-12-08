extends Node3D

class_name Game
@onready var pool_stick: Node3D = $PoolStick
@onready var camera_gimbal: Node3D = $PoolStick/CameraGimbal
@onready var ball_reader: RayCast3D = $PoolStick/BallReader
@onready var animation_player: AnimationPlayer = $PoolStick/AnimationPlayer

@onready var win_throw_target: Marker3D = $WinThrowTarget

@onready var cueball_spawn: Marker3D = $CueballSpawn
@onready var rack_spawn: Marker3D = $RackSpawn
@onready var cueball = $Cueball
@onready var pool_balls: Node3D = $PoolBalls

@export var ball_radius: float = 0.028
@export var mouse_sensitivity: float = 800
#@export var next_arena: PackedScene
@export var power_speed: float = 200.0

var power_change = 1
var shots : int = 0
var state = AIM
var power = 1
var pocket_dir = 0

enum {AIM, SET_POWER, SHOOT, WIN}

func _ready() -> void:
	for pockets in $PoolTable2/Pockets.get_children():
		if pockets is Area3D:
			pockets.body_entered.connect(_on_pocket_body_entered)
	cueball.stopped.connect(_on_ball_stopped)
	pool_balls.stopped.connect(_on_ball_stopped)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	pool_stick.hide()
	cueball.position = $CueballSpawn.position
	#$CameraGimbal.rotation.y = PI / 2
	#$CameraGimbal/GimbalInner.rotation.x = -1
	change_state(AIM)
	$UI/PowerLabel.hide()
	$UI.show_message("Get Ready")
	rack_nine_ball()
	ball_reader.show()
	
func change_state(new_state):
	state = new_state
	match state:
		AIM:
			cueball.linear_velocity = Vector3.ZERO
			cueball.angular_velocity = Vector3.ZERO
			cueball.freeze = true
			pool_stick.set_aiming(true)
			pool_stick.position = cueball.position
			pool_stick.show()
			set_start_angle()
			power = 0
			$UI.update_power_bar(power)
			if shots > 0:
				$UI.show_message("Next Shot")
			else:
				return
		SET_POWER:
			$UI/PowerLabel.show()
			$UI/PowerBar.show()
			pool_stick.set_aiming(false)
			power = 0
			animation_player.play("draw")
		SHOOT:
			animation_player.play("shoot")
			await get_tree().create_timer(.32).timeout
			$UI/PowerLabel.hide()
			$UI/PowerBar.hide()
			pool_stick.hide()
			cueball.freeze = false
			pool_balls.start_turn()
			cueball.start_turn()
			cueball.shoot(pool_stick.rotation.y, power / 100.0)
			shots += 1
			$UI.update_shots(shots)
		WIN:
			pool_balls.hide()
			pool_stick.set_aiming(false)
			pool_stick.global_position = cueball_spawn.global_position
			var dir: Vector3 = rack_spawn.global_position - pool_stick.global_position
			# Subtract PI / 2 (90 degrees right) to correct the leftward throw
			pool_stick.rotation = Vector3(0.0, atan2(-dir.x, -dir.z), 0.0)
			pool_stick.show()
			animation_player.play("throw")
			$UI.show_message("YOU WIN")
			await animation_player.animation_finished
			get_tree().reload_current_scene()
			#if next_arena:
				#get_tree().change_scene_to_packed(next_arena)
			#else:
				
func _input(event):
	#if event.is_action_pressed("reset"):
		#get_tree().reload_current_scene()
	if event.is_action_pressed("ui_cancel") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseMotion:
		if state == AIM and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			pool_stick.rotation.y -= event.relative.x / mouse_sensitivity
	if event.is_action_pressed("shoot"):
		if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		match state:
			AIM:
				change_state(SET_POWER)
			SET_POWER:
				change_state(SHOOT)
				
func _process(delta):
	if cueball.global_position.y < 0.5 and state == SHOOT:
		_on_pocket_body_entered(cueball)
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
		return
	if state != WIN:
		pass
		#$CameraGimbal.position = cueball.position
	match state:
		AIM:
			return
		SET_POWER:
			animate_power(delta)
		SHOOT:
			return
			
func rack_nine_ball() -> void:
	# 9-ball diamond rack offsets (row, col)
	var rack_layout := [
		Vector2(0, 0),    # 1-ball (front apex)
		Vector2(1, -0.5), # Row 2
		Vector2(1, 0.5),
		Vector2(2, -1.0), # Row 3 (9-ball goes in the center: index 4)
		Vector2(2, 0.0),  # Center spot -> we'll place Ball09 here
		Vector2(2, 1.0),
		Vector2(3, -0.5), # Row 4
		Vector2(3, 0.5),
		Vector2(4, 0.0)   # Row 5 (back apex)
	]
	
	# Order of balls so Ball01 is at the front and Ball09 is in the center
	var ball_order := [
		"Ball01", "Ball02", "Ball03",
		"Ball04", "Ball09", "Ball05",
		"Ball06", "Ball07", "Ball08"
	]

	var diameter := (ball_radius * 2.02) + 0.001
	var row_spacing := diameter * sqrt(3.0) / 2.0
	#rack spawn position
	var front_ball := Vector3(
		rack_spawn.global_position.x,
		cueball_spawn.global_position.y,
		rack_spawn.global_position.z
	)
	
	for i in range(ball_order.size()):
		var ball: RigidBody3D = $PoolBalls.get_node(ball_order[i])
		var offset: Vector2 = rack_layout[i]

		# Reset physics motion so balls don't fly away on re-rack
		ball.linear_velocity = Vector3.ZERO
		ball.angular_velocity = Vector3.ZERO

		# Position in 3D space (X = left/right, Y = up, Z = forward/back)
		ball.global_position = front_ball + Vector3(
			offset.y * diameter,
			0.0,
			-offset.x * row_spacing
		)
		
func animate_power(delta):
	power += power_speed * power_change * delta
	if power >= 100:
		power_change = -1
	if power <= 0:
		power_change = 1
	$UI.update_power_bar(power)

func set_start_angle() -> void:
	var ball_one: RigidBody3D = $PoolBalls.get_node("Ball01")
	var dir: Vector3 = ball_one.global_position - cueball.global_position
	pocket_dir = atan2(-dir.x, -dir.z)
	pool_stick.rotation.y = pocket_dir
	
func _on_pocket_body_entered(body: Node3D) -> void:
	if body == cueball:
		cueball.global_position = cueball_spawn.global_position
		$UI.show_message("Scratch")
		cueball.linear_velocity = Vector3.ZERO
		cueball.angular_velocity = Vector3.ZERO
		cueball.is_moving = false
		await get_tree().create_timer(2.0).timeout
		if not pool_balls.is_moving:
			change_state(AIM)

	elif body.get_parent() == pool_balls:
		# Hide and freeze the pocketed ball so it leaves the table
		body.hide()
		body.freeze = true
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.get_node("CollisionShape3D").set_deferred("disabled", true)

		# Win when the 9-ball is pocketed (or check if all balls are hidden)
		if body.name == "Ball09":
			change_state(WIN)

func _on_ball_stopped(_ball = null) -> void:
	if state == SHOOT and not cueball.is_moving and not pool_balls.is_moving:
		change_state(AIM)
