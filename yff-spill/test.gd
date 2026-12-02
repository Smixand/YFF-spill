extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready():
	$CanvasLayer/Control/TextureRect.set_anchors_preset(Control.PRESET_CENTER)
	$CanvasLayer/Control/TextureRect.position = -$CanvasLayer/Control/TextureRect.size / 2
