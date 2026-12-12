extends Node2D
@onready var dogllabytitle = $Dogllabytitle
@onready var conductor = $Conductor
@onready var animation_player = $AnimationPlayer
@onready var caramelo = $Caramelo
@onready var dog = $Dog
const STORY_TIME = preload("uid://lg8h7jtdmg13")

var active = false
var switch = false
@onready var score_text_2 = $ScoreText2
var can_press_play = false

func _ready():
	Global.VisualCrotchet.connect(visual_beat)
	
func start_song():
	conductor.play_from_beat()
	
	caramelo.hide()
	dog.hide()
	score_text_2.hide()
	active = true
	animation_player.play("new_animation")

func _process(delta):
	dogllabytitle.scale = lerp(dogllabytitle.scale, Vector2.ONE, delta*4)
	dogllabytitle.rotation_degrees = lerp(dogllabytitle.rotation_degrees, 0.0, delta*4)
	
	caramelo.scale = lerp(caramelo.scale, Vector2.ONE, delta*8)
	dog.scale = lerp(dog.scale, Vector2.ONE, delta*8)
	
	if Input.is_action_just_pressed("enter_key"):
		Global.NextKey.emit()
		animation_player.play("new_animation_2")
		
	
	if can_press_play == true and Input.is_action_just_pressed("confirm_key"):
		Global.NextKey.emit()
		animation_player.play("new_animation_2")
		
		


func visual_beat(s):
	if active == false:
		return
	
	if Global.visual_beat_count == 16:
		caramelo.show()
		dog.show()
		score_text_2.show()
		can_press_play = true
		
	if Global.visual_beat_count >= 16:
		dogllabytitle.scale = Vector2(.8, 1.2)
		dog.scale = Vector2(1.3, .7)
		caramelo.scale = Vector2(1.3, .7)
		
		if switch == false:
			dogllabytitle.rotation_degrees = -5
			switch = true
		else:
			dogllabytitle.rotation_degrees = 5
			switch = false


func next():
	get_parent().story_time.start()
	
	queue_free()

func _on_conductor_song_ended():
	conductor.play_from_beat()
