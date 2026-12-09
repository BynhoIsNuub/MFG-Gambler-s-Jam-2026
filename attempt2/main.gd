extends Node

@onready var game_camera = $GameCamera
@onready var song_manager = $SongManager
@onready var visual_calibrator = $VisualCalibrator

func _ready():
	Global.main = self
	Global.song_manager = song_manager
	
	if Global.skip_calibration == true:
		visual_calibrator.queue_free()
		
		song_manager._start_song()

func _calibrated():
	
	song_manager._start_song()
	
	Global.skip_calibration = true
