extends CharacterBody2D

@export var sprite : Node2D
@export var spd : Vector2
@export var grv : float = .5
@export var scale_delta : int = 8
@export var desapear_delta : float = 1
func _ready():
	velocity.x = spd.x*randf_range(-1, 1)
	velocity.y = spd.y
	
	sprite.scale = Vector2(.5, 1.5)


func _process(delta):
	velocity.y += grv
	
	sprite.scale = lerp(sprite.scale, Vector2.ONE, delta*scale_delta)
	modulate.a -= delta*desapear_delta
	
	if modulate.a <= 0:
		queue_free()
	
	move_and_slide()
