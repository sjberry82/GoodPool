extends Ball

class_name Cueball

@export var max_shot_impulse: float = 5.0

func shoot(angle: float, power_percent: float) -> void:
	var direction = Vector3.FORWARD.rotated(Vector3.UP, angle)
	apply_central_impulse(direction * max_shot_impulse * power_percent)
