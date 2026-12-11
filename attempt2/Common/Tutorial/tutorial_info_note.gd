extends Node2D


func _process(delta):
	position.x -= 16/Global.crotchet*delta
