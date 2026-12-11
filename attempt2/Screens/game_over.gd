extends Node2D
var can_respawn = false

func _process(delta):
	if Input.is_action_just_pressed("confirm_key") and can_respawn == true:
		Global.respawn()
		queue_free()
	
	if Input.is_action_just_pressed("return_key") and can_respawn == true:
		
		Global.checkpoint_beat = 0
		Global.respawn()
		queue_free()



func _on_timer_timeout():
	can_respawn = true
	
