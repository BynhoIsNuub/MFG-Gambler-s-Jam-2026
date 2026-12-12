extends Node2D

@onready var conductor = $Conductor

var index = 0

@onready var arr = [$One, $Two, $Three, $Four]
var active = false
@onready var animation_player = $AnimationPlayer

func start():
	active = true
	conductor.play()
	animation_player.play("new_animation")
	

func _process(delta):
	if active == false:
		return
	
	if Input.is_action_just_pressed("confirm_key"):
		index += 1
		Global.NextKey.emit()
		if index < 4:
			arr[index-1].visible = false
			arr[index].visible = true
		else:
			get_parent().song_manager._start_song()
			queue_free()
		

func _on_conductor_finished():
	conductor.play_from_beat()
