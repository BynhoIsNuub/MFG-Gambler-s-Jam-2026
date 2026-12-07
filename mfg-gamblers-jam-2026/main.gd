extends Node

@onready var game_camera = $GameCamera
@onready var song_manager = $SongManager

func _calibrated():
	song_manager._start_song()
