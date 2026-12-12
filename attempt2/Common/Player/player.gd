extends Node2D
@onready var timer = $Timer
@onready var sprite = $Sprite

@onready var rects = [$Hp, $Hp2, $Hp3]
const GAME_OVER = preload("uid://bcx7h7sa0a3ls")
var talk = false
func _ready():
	Global.VisualCrotchet.connect(_beat)
	Global.PlayerMove.connect(player_move)

func _process(delta):
	scale = lerp(scale, Vector2.ONE, delta*8)
	skew = lerp(skew, 0.0, delta*8)
	
	if Global.player_hp == 0:
		var song_manager =  get_parent()
		var  main = song_manager.get_parent()
		
		
		var g = GAME_OVER.instantiate()
		main.camera_move_to = main.default_camera_pos
		main.game_camera.position = main.default_camera_pos
		
		main.add_child(g)
		song_manager.queue_free()
		
		rects[0].hide()
		rects[1].hide()
		rects[2].hide()
	
	
	if Global.player_hp == 1:
		rects[0].show()
		rects[1].hide()
		rects[2].hide()
	
	if Global.player_hp == 2:
		rects[0].show()
		rects[1].show()
		rects[2].hide()
	
	if Global.player_hp == 3:
		rects[0].show()
		rects[1].show()
		rects[2].show()
		
	


func _beat(beat_n):
	if talk == true:
		return
	
	
	scale = Vector2(1.3, .7)

func player_move():
	talk = true
	
	sprite.play("default")
	sprite.play("bark")
	
	var p = ["Skew", "Scale"].pick_random()
	
	match p:
		"Skew":
			skew = deg_to_rad([-45, 45].pick_random())
		"Scale":
			
			scale = [Vector2(.5, 1.5), Vector2(1.5, .5)].pick_random()
			
	timer.stop()
	timer.start()
	
	


func _on_timer_timeout():
	talk = false


func _on_sprite_animation_finished():
	sprite.play("default")
