extends Node2D

@onready var enemy = $Enemy
@onready var conductor = $Conductor

@onready var ui = $UI
@onready var scrolling_line = $UI/Player/Control/ScrollingLine
@onready var volume_bar_control = $UI/Player/VolumeBar/VolumeBarControl
const NOTE_CLASS = preload("uid://pjb7c0bfug7t")


var started = false

@export var start_position = Vector2(10, 80)
var player_time = false
var player_bar = [[2, 50]] 

var crank_lvl = 1
var key = ""
var some_action_pressed = false

var confirm_pressed = false
var left_pressed = false
var right_pressed = false

var g_delta = 0
var key_buffer : float = 0
var beat_buffer : float = 0
var down_beat_buffer : float = 0

var beat_pressed = false
var has_spawned_for_the_bar = false

var untrigger_player_time = [-1, -1]

var player_notes = [[25, "confirm_key", "sample"], [41, "confirm_key", "sample"], [45, "confirm_key", "sample"], [46, "confirm_key", "sample"], [53, "confirm_key", "sample"], [55, "confirm_key", "sample"], [56, "confirm_key", "sample"], [64, "confirm_key", "sample"], [65, "confirm_key", "sample"], [68, "confirm_key", "sample"], [69, "confirm_key", "sample"], [70, "confirm_key", "sample"], [71, "confirm_key", "sample"], [72, "confirm_key", "sample"], [75, "confirm_key", "sample"], [76, "confirm_key", "sample"], [77, "confirm_key", "sample"], [78, "confirm_key", "sample"], [80, "confirm_key", "sample"], [81, "confirm_key", "sample"], [82, "confirm_key", "sample"], [85, "confirm_key", "sample"], [86, "confirm_key", "sample"], [87, "confirm_key", "sample"], [88, "confirm_key", "sample"], [89, "confirm_key", "sample"], [91, "confirm_key", "sample"], [92, "confirm_key", "sample"], [93, "confirm_key", "sample"]]


var new_notes = []

func _ready():
	Global.VisualCrotchet.connect(visual_beat)
	Global.InputCrotchet.connect(input_beat)
	
	Global.InputDownBeat.connect(input_down_beat)
	ui.hide()
	
	
	


func _process(delta):
	if started == false:
		return
	
	
	spawn_player_notes()
#	print(float(crank_lvl)/11.0)
	volume_bar_control.scale.y = float(crank_lvl)/11.0
	

	if player_time == false and untrigger_player_time[0]-1 == Global.visual_bar_count:
		player_time = true

	if player_time == true and untrigger_player_time[1]-1 <= Global.visual_bar_count:
		player_time = false
		untrigger_player_time = [-1, -1] 
	
	
	registering_beats(delta)
	
	var scroll_size = conductor.song_position_in_beats*16
	
	#scrolling_line.position.y = lerp(scrolling_line.position.y, start_position.y + scroll_size, conductor.crotchet)
	scrolling_line.position.y += 16/Global.crotchet*delta
	
	enemy.scale = lerp(enemy.scale, Vector2.ONE, delta*8)



# Beats
func registering_beats(delta):
	key = key_registering()
	
	g_delta = delta
	
	#print(key)
	
	if some_action_pressed == true:
		key_buffer = Global.beat_excuse*delta
	
	crank_lvl = clamp(crank_lvl, 1, 11)
	
	
	if beat_buffer > 0 and key_buffer > 0 and key != "":
		Global.BeatHit.emit(key)
		
		key_buffer = 0
		beat_buffer = 0
		
		beat_pressed = true
		
		## EASYCHARTING
		#new_notes.append([Global.input_beat_count - untrigger_player_time[0]*4, key, "sample"], )
		#print(new_notes)
		
		if key == "left_key":
			crank_lvl -= 1
			print(crank_lvl)
		
		if key == "right_key":
			crank_lvl += 1
		
		key = ""
		some_action_pressed = false
		
		if player_time == false:
			pass
		
		
	
	
	if down_beat_buffer > 0 and key_buffer and key != "":
		Global.DownHit.emit(key)
		
		key_buffer = 0
		
		
		key = ""
		some_action_pressed = false
		
		if key == "left_key":
			crank_lvl -= 1
			print(crank_lvl)
		
		if key == "right_key":
			crank_lvl += 1
		
		if player_time == false:
			pass
		
		
		
	
	key_buffer = clamp(key_buffer-delta, 0, 999)
	beat_buffer = clamp(beat_buffer-delta, 0, 999)
	down_beat_buffer = clamp(down_beat_buffer-delta, 0, 999)
	


func spawn_player_notes():
	if player_bar.size() <= 0:
		return
	
	untrigger_player_time = player_bar[0].duplicate(true)
	
	if has_spawned_for_the_bar == true:
		if Global.visual_bar_count == player_bar[0][1]:
			player_bar.remove_at(0)
			
			has_spawned_for_the_bar = false
		return
	
	if Global.visual_bar_count+3 >= player_bar[0][0]:
		
		#var start_scroll_line_v = Vector2(-8, -704.0)
		
		
		var color_r_start = ColorRect.new()
		color_r_start.position = Vector2(-8, -16*(player_bar[0][0]-1)*4) #+ start_scroll_line_v
		color_r_start.size = Vector2(16, 1)
		
		scrolling_line.add_child(color_r_start)
		
		var color_r_end = ColorRect.new()
		color_r_end.position = Vector2(-8, -(player_bar[0][1]-1)*16*4) #+ start_scroll_line_v
		color_r_end.size = Vector2(16, 1)
		
		scrolling_line.add_child(color_r_end)
		
		
		for i in player_notes:
			var n = NOTE_CLASS.instantiate()
			n.position.y = -i[0]*16     +  -16*(player_bar[0][0]-1)*4
			
			scrolling_line.add_child(n)
		
		has_spawned_for_the_bar = true
	
	


func key_registering():
	if Input.is_action_just_pressed("confirm_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		return "confirm_key"
	
	if Input.is_action_just_pressed("return_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		return "return_key"
		
	if Input.is_action_just_pressed("left_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		return "left_key"
	
	if Input.is_action_just_pressed("right_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		return "right_key"
	
	return ""

func input_beat(d):
	beat_buffer = Global.beat_excuse*g_delta
	
	beat_pressed = false

func input_down_beat(down_number):
	down_beat_buffer = Global.beat_excuse*g_delta
	
	beat_pressed = false
	

func song_time():
	var time = conductor.song_position
	return time

func _start_song():
	started = true
	ui.show()
	conductor.play_from_beat()
	scrolling_line.position.y += Global.visual_latency*Global.crotchet
	
	start_position = scrolling_line.position

func visual_beat(beat_n):
	enemy.scale = Vector2(1.3, .7)
	
	


func _on_area_2d_area_entered(area):
	if area.is_in_group("Note") != true:
		return
	
	area.modulate.a = .5
	
	
	
