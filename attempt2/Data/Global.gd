extends Node

# On Ready
# Main Node and Managers
@onready var main = get_tree().root.get_node("Main")
@onready var song_manager = main.get_node("SongManager")
const MAIN = preload("uid://q6mt2bxf573k")

var player_hp = 3

## Signals 
@warning_ignore_start("unused_signal")

# Conductor 
signal InputBar(bar_number)
signal VisualBar(bar_number)

signal InputCrotchet(beat_number)
signal VisualCrotchet(beat_number)
signal RealCrotchet

signal InputDownBeat(beat_number)
signal VisualDownBeat(down_number)

signal SongEnded(id)
signal Calibrated

signal BeatHit(key)
signal DownHit(key)
signal BeatLost
signal PlayerMove
signal NextKey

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

@export var beat_excuse : float = 10
@export var default_beat_excuse : float = 10
@export var checkpoint_beat = 0

@export var needs_beats = false
@export var input_beat_count = 0
@export var visual_beat_count = 0

@export var total_beat_count = 0
@export var visual_bar_count = 0

@export var input_bar_count = 0
@export var real_beat_count = 0

@export var anti_spam = false

@export var input_down_count = 0
@export var visual_down_count = 0

var crotchet : float = 0
var skip_calibration = false
var title_screen = true

func _ready():
	randomize()

func respawn():
	restart_game()
	
	main.set_name("MAINOLD")
	main.queue_free()
	
	var m = MAIN.instantiate()
	m.set_name("Main")
	get_tree().root.add_child(m)
	
	main = get_tree().root.get_node("Main")
	song_manager = main.get_node("SongManager")

func restart_game():
	game_over = false
	
	player_hp = 3
	
	input_beat_count = 0
	visual_beat_count = 0
