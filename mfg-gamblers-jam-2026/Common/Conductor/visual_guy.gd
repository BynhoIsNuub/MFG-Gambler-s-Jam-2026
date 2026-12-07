extends Node2D

@onready var lil_guy_1 = $LilGuy1
@onready var lil_guy_2 = $LilGuy2
@onready var lil_guy_3 = $LilGuy3
@onready var lil_guy_4 = $LilGuy4
@onready var lil_timer = $LilTimer

func _ready():
	Global.VisualCrotchet.connect(beat)

func beat(beat):
	match beat:
		1:
			lil_guy_1.play("flash")
			lil_timer.start()
		2:
			lil_guy_2.play("flash")
			lil_timer.start()
		3:
			lil_guy_3.play("flash")
			lil_timer.start()
		4:
			lil_guy_4.play("flash")
			lil_timer.start()
		


func _on_lil_timer_timeout():
	lil_guy_1.play("default")
	lil_guy_2.play("default")
	lil_guy_3.play("default")
	lil_guy_4.play("default")
