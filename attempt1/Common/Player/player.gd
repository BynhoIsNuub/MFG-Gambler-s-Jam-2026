extends Node2D

func _ready():
	Global.VisualCrotchet.connect(_beat)

func _process(delta):
	scale = lerp(scale, Vector2.ONE, delta*8)

func _beat(beat_n):
	scale = Vector2(1.3, .7)
	
