extends Node2D

@onready var latency_text = $StarGuy/LatencyText
@onready var latency_text_2 = $LatencyText2
@onready var conductor = $Conductor

@onready var info_1 = $Info1
@onready var info_2 = $Info2

@onready var hit_timer_label = $HitTimerLabel
@onready var star_guy = $StarGuy

@onready var lil_beep = $LilBeep

const CALIBRATOR = preload("uid://h3ctt7td6g7l")
@onready var delay_timer = $DelayTimer
var delay = false

var star_pos = Vector2.ZERO
var star_def = Vector2(160, 154)

var visual_latency = 0

func _ready():
	show()
	
	conductor.play_from_beat()
	
	info_2.visible = false
	info_1.visible = true


func _process(delta):
	
	latency_text.text = "[center]" + str(ceil(visual_latency)) + "ms"
	
	if Input.is_action_pressed("left_key") and delay == false:
		visual_latency -= 10
		
		lil_beep.pitch_scale = (1 + float(visual_latency)/250)+.1
		lil_beep.play()
		
		delay = true
		delay_timer.start()
		
	if Input.is_action_pressed("right_key") and delay == false:
		visual_latency += 10
		
		lil_beep.pitch_scale = (1 + float(visual_latency)/250)+.1
		
		lil_beep.play()
		
		delay = true
		delay_timer.start()
	
	
	star_pos.x = (float(visual_latency)/10)*16
	star_pos.x = clamp(star_pos.x, -110, 110)
	star_guy.position = star_def + star_pos
	
	visual_latency = clamp(visual_latency, -250, 250)
	Global.visual_latency = float(visual_latency)/1000
	
	
	
	if Input.is_action_just_pressed("confirm_key"):
		var c = CALIBRATOR.instantiate()
		Global.main.add_child(c)
		queue_free()


func calibration_ended():
	info_1.visible = false
	info_2.visible = true


func _on_conductor_song_ended() -> void:
	$Restart.start()


func _on_timer_timeout():
	latency_text_2.visible = false


func _on_delay_timer_timeout():
	delay = false


func _on_restart_timeout():
	conductor.play_from_beat()
