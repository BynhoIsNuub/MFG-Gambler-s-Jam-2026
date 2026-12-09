extends Node

# On Ready
# Main Node and Managers
@onready var main = get_tree().root.get_node("Main")
@onready var song_manager = main.get_node("SongManager")


## Signals 
@warning_ignore_start("unused_signal")

# Conductor 
signal InputBar(bar_number)
signal VisualBar(bar_number)

signal InputCrotchet(beat_number)
signal VisualCrotchet(beat_number)

signal InputDownBeat(beat_number)
signal VisualDownBeat(down_number)

signal SongEnded(id)
signal Calibrated

signal BeatHit(key)
signal DownHit(key)

signal PressedAKey(key)

# Battles
var game_over = false

var tutorial = true

# Conductor
@export var final_latency : float = 0
@export var visual_latency : float = 0

########
var has_calibrated = false

@export var safe_beats : int = 0
@export var beat_excuse : float = 16
@export var default_beat_excuse : float = 16
@export var needs_beats = false

@export var input_beat_count = 0
@export var visual_beat_count = 0
@export var total_beat_count = 0
@export var visual_bar_count = 0
@export var input_bar_count = 0

@export var anti_spam = false

@export var input_down_count = 0
@export var visual_down_count = 0

var crotchet : float = 0

func _ready():
	randomize()

func restart_game():
	game_over = false
	
	input_beat_count = 0
	visual_beat_count = 0
