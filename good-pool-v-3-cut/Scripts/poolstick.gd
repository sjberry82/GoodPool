extends Node3D

@onready var ball_reader: RayCast3D = $BallReader
@export var ball_label: Label
@export var cueball: Cueball 

func _ready() -> void:
	ball_reader.target_position = Vector3.FORWARD * 8.0
	ball_reader.add_exception(cueball)
	
func _physics_process(_delta: float) -> void:
	if not ball_reader.enabled:
		return
	if ball_reader.is_colliding():
		var collider: Node3D = ball_reader.get_collider()
		#print("Hit: ", collider.name, " | Type: ", collider.get_class())
		if collider is RigidBody3D:
			ball_label.text = str("Aiming at ") + collider.name
		else:
			ball_label.text = ""
	else:
		ball_label.text = ""
		
func set_aiming(active: bool) -> void:
	ball_reader.enabled = active
	if not active:
		ball_label.text = ""
