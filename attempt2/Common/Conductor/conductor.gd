extends AudioStreamPlayer
class_name Conductor

@onready var parent = get_parent()

# Variables
@export var bpm : float = 100
@export var crotchets_per_bar : int = 4


# Tracking the beat and song position
@export var song_position : float
var song_position_in_beats = 0

@onready var song_length = stream.get_length()
var has_ended = false
var has_looped = false

@export var beats_before_start : float = 0
var total_beat_count : int = 0
var crotchet : float = 0
var down_beat : float = 0


var last_reported_visual_beat : float = 0
var last_reported_input_beat : float = 0
var last_reported_real_beat : float = 0

var last_reported_visual_down : float = 0
var last_reported_input_down : float = 0

# Offset
@export var offset : float = 0.2 # positive means the song must be minussed!
@export var add_offset : float # additional, per level offset.
@export var off_set_static : float = 0.4
@export var has_offset_adjusted = false

@export var input_beat_number = 1 # 1 or 2 or 3 or 4
@export var visual_beat_number = 1 # 1 or 2 or 3 or 4

@export var visual_down_number = 1
@export var input_down_number = 1

@export var bar_number = 1

@export var input_bar_number = 0
@export var visual_bar_number = 0

@export var beats_till_emit = 0

@export var loopable = false

# Determining how close to the beat an event is
var closest : float = 0
var time_off_beat: float = 0.0
signal SongEnded

# Called when the node enters the scene tree for the first time.
func _ready():
	crotchet = 60 / bpm
	down_beat = 60 / bpm
	Global.crotchet = crotchet
	
	total_beat_count = floor(song_length * bpm / 60)
	
	Global.input_beat_count = 0
	Global.visual_beat_count = 0
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	var s = get_playback_position() + AudioServer.get_time_since_last_mix()
	
	#print(str(ceil(s*100)+1) + "- POSITION") 
	#print(str(floor(song_length*100)) + "- SONG LENGTH")
	
	if floor(s*50)+3 >= floor(song_length*50) and has_ended == false:
		has_ended = true
		
		Global.SongEnded.emit(self)
		SongEnded.emit()
	
	
	if playing: 
		song_position = get_playback_position() + AudioServer.get_time_since_last_mix()
		song_position -= AudioServer.get_output_latency()
		song_position_in_beats = int(floor(song_position / crotchet)) + beats_before_start
		
		_report_beat()
	

	


func _report_beat():
	
	
	## REAL BEATS
	
	if (last_reported_real_beat) < song_position:
		Global.RealCrotchet.emit()
		
		last_reported_real_beat += crotchet
	
	if (last_reported_input_beat + Global.final_latency) < song_position:
		if input_beat_number > crotchets_per_bar:
			input_bar_number += 1
			Global.input_bar_count += 1
			
			Global.InputBar.emit(bar_number)
			
			input_beat_number = 1
		
		
		
		var can_emit = true
		
		if loopable and Global.input_beat_count == total_beat_count:
			can_emit = false
		
		if can_emit == true:
			if beats_till_emit <= Global.input_beat_count:
				Global.InputCrotchet.emit(input_beat_number)
				#print("INPUTBEAT" + str(Time.get_ticks_msec()))
		
		Global.input_beat_count += 1
		
		#print(str(beat_number) + "   " + str(timer.time_left))
		
		input_beat_number += 1
		last_reported_input_beat += crotchet
	
	
	## VISUAL BEATS
	if (last_reported_visual_beat + Global.visual_latency) < song_position:
		if visual_beat_number > crotchets_per_bar:
			Global.visual_bar_count +=1
			visual_bar_number += 1
			Global.VisualBar.emit(bar_number)
			visual_beat_number = 1
		var _can_emit = true
		
		if loopable and Global.visual_beat_count == total_beat_count:
			_can_emit = false
		
		if _can_emit == true:
			if beats_till_emit <= Global.visual_beat_count:
				Global.VisualCrotchet.emit(visual_beat_number)
			
		Global.visual_beat_count += 1
		
		#print(str(beat_number) + "   " + str(timer.time_left))
		
		visual_beat_number += 1
		last_reported_visual_beat += crotchet
	
	
	
	## DOWNS
	# VISUAL
	if (last_reported_visual_down + Global.visual_latency) + (30/bpm) < song_position:
		Global.VisualDownBeat.emit(down_beat)
		Global.visual_down_count += 1
		
		visual_down_number += 1
		last_reported_visual_down += down_beat
	
	# INPUT
	if (last_reported_input_down + Global.final_latency) + (30/bpm) < song_position:
		Global.InputDownBeat.emit(last_reported_input_down)
		#print("DOWNBEAT" + str(Time.get_ticks_msec()))
		Global.input_down_count += 1
		
		input_down_number += 1
		last_reported_input_down += down_beat
		
	


func reload():
	playing = false
	stop()
	
	song_length = stream.get_length()
	
	has_ended = false
	song_position = 0
	
	Global.real_beat_count = 0
	last_reported_input_beat = 0
	last_reported_visual_beat = 0
	last_reported_real_beat = 0
	
	
	last_reported_visual_down = 0
	last_reported_input_down = 0
	
	input_beat_number = 1
	visual_beat_number = 1
	visual_down_number = 1
	
	Global.visual_bar_count = 0
	Global.input_bar_count = 0
	
	bar_number = 0
	
	closest = 0
	time_off_beat = 0.0
	
	Global.input_beat_count = 0
	Global.visual_beat_count = 0
	


func play_from_beat(beat = 0, offset = 0):
	reload()
	
	Global.total_beat_count = total_beat_count
	Global.crotchet = crotchet
	
	play()
	seek(beat * crotchet)
	
	song_position = get_playback_position() + AudioServer.get_time_since_last_mix()
	song_position -= AudioServer.get_output_latency()
	
	if beat != 0:
		## Update Beats
		while (last_reported_input_beat + Global.final_latency) < song_position:
			
			if input_beat_number > crotchets_per_bar:
				input_bar_number += 1
				Global.input_bar_count += 1
				
				
				input_beat_number = 1
			
			
			Global.input_beat_count += 1
			
			input_beat_number += 1
			last_reported_input_beat += crotchet
			
			
		while (last_reported_visual_beat + Global.visual_latency) < song_position:
			if visual_beat_number > crotchets_per_bar:
				Global.visual_bar_count +=1
				visual_bar_number += 1
				visual_beat_number = 1
				
			Global.visual_beat_count += 1
			
			
			visual_beat_number += 1
			last_reported_visual_beat += crotchet



		while (last_reported_input_down + Global.final_latency) + (30/bpm) < song_position:
			Global.input_down_count += 1
			
			input_down_number += 1
			last_reported_input_down += down_beat


		while (last_reported_visual_down + Global.visual_latency) + (30/bpm) < song_position:
			Global.visual_down_count += 1
			
			visual_down_number += 1
			last_reported_visual_down += down_beat
	

	
	
	beats_before_start = offset
	input_beat_number = beat % crotchets_per_bar+1
	visual_beat_number = beat % crotchets_per_bar+1
	
	
