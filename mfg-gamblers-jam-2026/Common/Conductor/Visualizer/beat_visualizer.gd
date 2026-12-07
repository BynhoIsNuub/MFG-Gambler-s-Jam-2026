extends Node2D

@export var layout = 1

# First Layout
@onready var layout_1 = $Layout1

@onready var sprite = $Layout1/Sprite

@onready var sprite_2 = $Layout1/Sprite2
@onready var sprite_3 = $Layout1/Sprite3


@onready var visible_timer = $VisibleTimer


# Second Layout
@onready var layout_2 = $Layout2

@onready var _1_ball = $"Layout2/1Ball"
@onready var _2_ball = $"Layout2/2Ball"
@onready var _3_ball = $"Layout2/3Ball"
@onready var moon = $Layout2/Moon

@onready var hit_box = $Layout1/Sprite/HitBox
@onready var pressed_lil_bar = $Layout1/Sprite/PressedLilBar

func _process(delta):
	moon.scale = lerp(moon.scale, Vector2.ONE, delta*10)
	hit_box.modulate.a = clamp(hit_box.modulate.a-delta*2, 0, 1)
	pressed_lil_bar.modulate.a = clamp(pressed_lil_bar.modulate.a-delta*2, 0, 1)




func _ready():
	match layout:
		1:
			layout_1.visible = true
			moon = sprite
			layout_2.visible = false
		2:
			layout_1.visible = false
			layout_2.visible = true
	
	Global.BeatHit.connect(hit)
	Global.DownHit.connect(hit)
	Global.VisualCrotchet.connect(beat)
	Global.VisualDownBeat.connect(down_beat)
	Global.PressedAKey.connect(key_pressed)

func hit(beat):
	hit_box.modulate.a = 1

func key_pressed():
	pressed_lil_bar.modulate.a = 1
	#print("PRESSED" + str(Time.get_ticks_msec()))


func beat(beat_number):
	match layout:
		1:
			moon.scale = Vector2(.8, 1.2)
			sprite.play("beat")
			
			sprite_2.play("default")
			sprite_3.play("default")
		2:
			match beat_number:
				1:
					_1_ball.play("beat")
				2:
					_2_ball.play("beat")
				3:
					_3_ball.play("beat")
				4:
					
					moon.scale = Vector2(.8, 1.2)
					moon.play("beat")
			
			visible_timer.start()
	

func down_beat(down):
	match layout:
		1:
			sprite.play("default")
			
			sprite_2.play("beat")
			sprite_3.play("beat")
	


func _on_visible_timer_timeout():
	_1_ball.play("default")
	_2_ball.play("default")
	_3_ball.play("default")
	moon.play("default")
