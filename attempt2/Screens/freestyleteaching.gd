extends Node2D

@onready var conductor = $Conductor

var index = 0

@onready var arr = [$One, $One2, $One3, $One4, $One5, $One6, $One7]
var active = false
@onready var animation_player = $AnimationPlayer
@onready var animated_sprite_2d = $AnimatedSprite2D

func _ready():
	animated_sprite_2d.hide()
	conductor.play_from_beat()

func _process(delta):
	
	if index == 4:
		animated_sprite_2d.show()
	
	if Input.is_action_just_pressed("confirm_key"):
		index += 1
		Global.NextKey.emit()
		if index < 7:
			arr[index-1].visible = false
			arr[index].visible = true
		else:
			
			Global.checkpoint_beat = 0
			Global.respawn()
			queue_free()

		

func _on_conductor_finished():
	conductor.play_from_beat()
