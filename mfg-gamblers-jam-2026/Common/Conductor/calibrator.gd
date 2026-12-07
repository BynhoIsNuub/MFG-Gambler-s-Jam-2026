extends Node2D

const CALIBRATOR = preload("uid://h3ctt7td6g7l")

@onready var latency_text_2 = $LatencyText2
@onready var latency_text = $LatencyText
@onready var conductor = $Conductor

@onready var info_1 = $Info1
@onready var info_2 = $Info2

@onready var hit_timer_label = $HitTimerLabel

var latency = 0
var latency_array : Array = []

var pitch = 0

var beat_done = true
var early_press = false

var started = false
var can_finish = false
var first_easy = true

@onready var orchestra_hit = $OrchestraHit

func _ready():
	Global.InputCrotchet.connect(beat)
	Global.VisualDownBeat.connect(down_beat)
	show()

	info_2.visible = false
	info_1.visible = true


func _process(delta):
	
	latency_text.text = "[center]Your Latency : " + str(round(Global.final_latency*1000)) + "ms"

	if Input.is_action_just_pressed("enter_key"):
		Global.Calibrated.emit()
		Global.final_latency = -35
		Global.main._calibrated()
		
		queue_free()


	if can_finish == true:
		if Input.is_action_just_pressed("confirm_key"):
			Global.Calibrated.emit()
			Global.main._calibrated()
			
			queue_free()

		if Input.is_action_just_pressed("return_key"):
			
			Global.final_latency = 0
			var b = CALIBRATOR.instantiate()
			get_parent().add_child(b)

			queue_free()


	if started == false and Input.is_action_just_pressed("confirm_key"):
		started = true

		conductor.play_from_beat()

	if started == false:
		return

	find_latency(delta)

func find_latency(delta):
	if conductor.song_position_in_beats < 1:
		return

	if Global.input_beat_count < 5:
		return

	if Input.is_action_just_pressed("confirm_key"):
		pitch += .25
		orchestra_hit.pitch_scale = 1 + pitch
		orchestra_hit.play()
		
		if beat_done == false:
			
			early_press = true
		else:
			hit_timer_label.start()
			latency_text_2.visible = true

			latency_array.append(latency)
			latency = 0



	if early_press == true and beat_done == false:
		latency -= delta

	if beat_done == true and early_press == false:
		latency += delta


func beat(beat_number):
	if conductor.input_beat_number > 4:
		return

	if Global.input_beat_count < 5:
		return


	beat_done = true
	
	if early_press == true:
		latency_array.append(latency)
		
		
		latency = 0
		latency_text_2.visible = true
		hit_timer_label.start()
		
		early_press = false

		return



func down_beat(beat_number):

	if Global.input_beat_count < 5:
		return

	latency = 0
	beat_done = false




func calibration_ended():
	can_finish = true

	var f : float = 0.0
	for i in latency_array:
		f += i
	
	Global.final_latency = (float(f) / float(latency_array.size()))
	info_1.visible = false
	info_2.visible = true
	
	pitch = 0


func _on_conductor_song_ended() -> void:
	calibration_ended()


func _on_timer_timeout():
	latency_text_2.visible = false
