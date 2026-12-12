extends Node2D
const FREESTYLETEACHING = preload("uid://ctb3xc0xv6cfi")

func _process(delta: float) -> void:
	
	if Input.is_action_just_pressed("confirm_key"):
		var f = FREESTYLETEACHING.instantiate()
		get_parent().add_child(f)
		
		queue_free()
