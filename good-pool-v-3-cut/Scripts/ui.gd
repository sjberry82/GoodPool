extends Node

class_name UI

@onready var ball_label: Label = $BallLabel
@onready var shots: Label = $Shots
@onready var power_bar: TextureProgressBar = $PowerBar

var bar_textures = {
	"green": preload("res://Assets/Textures/bar_green_long.png"),
	"yellow": preload("res://Assets/Textures/bar_yellow_long.png"),
	"orange": preload("res://Assets/Textures/bar_orange_long.png"),
	"red": preload("res://Assets/Textures/bar_red_long.png")
	}
	
# Alternative color changing procedure - use the white bar texture.
#var grad = preload("res://gyr_gradient.tres")

func update_shots(value):
	shots.text = "SHOT %s" % value
	
func update_power_bar(value):
	power_bar.texture_progress = bar_textures["red"]
	if value >= 90:
		power_bar.texture_progress = bar_textures["green"]
	elif value > 70:
		power_bar.texture_progress = bar_textures["yellow"]
	elif value > 30:
		power_bar.texture_progress = bar_textures["orange"]
	# Uncomment this line to set the color based on the gradient.
	# And remove the lines above
	#power_bar.modulate = grad.sample(value / 100.0)
	power_bar.value = value

func show_message(text):
	$Message.text = text
	$Message.show()
	await get_tree().create_timer(2).timeout
	$Message.hide()
