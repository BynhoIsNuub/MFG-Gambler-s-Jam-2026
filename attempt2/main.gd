extends Node

@onready var game_camera = $GameCamera
@onready var song_manager = $SongManager
@onready var visual_calibrator = $VisualCalibrator

var default_camera_pos : Vector2
var camera_move_to  :Vector2

func _ready():
	default_camera_pos = game_camera.position
	camera_move_to = default_camera_pos
	
	Global.main = self
	Global.song_manager = song_manager
	
	if Global.skip_calibration == true:
		visual_calibrator.queue_free()
		
		song_manager._start_song()

func _process(delta):
	game_camera.position = lerp(game_camera.position, camera_move_to, delta*4)

func _calibrated():
	
	song_manager._start_song()
	
	Global.skip_calibration = true
