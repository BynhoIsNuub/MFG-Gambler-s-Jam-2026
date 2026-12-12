extends Node

@onready var title_screen = $TitleScreen
@onready var game_camera = $GameCamera
@onready var song_manager = $SongManager
@onready var visual_calibrator = $VisualCalibrator

@onready var story_time = $StoryTime

var default_camera_pos : Vector2
var camera_move_to  :Vector2
@onready var hit_sfx = $HitSFX

func _ready():
	default_camera_pos = game_camera.position
	camera_move_to = default_camera_pos
	
	Global.main = self
	Global.song_manager = song_manager
	Global.NextKey.connect(play_hit)
	
	if Global.skip_calibration == true:
		visual_calibrator.queue_free()
		
		story_time.queue_free()
		title_screen.queue_free()
		
		song_manager._start_song()
		

func _process(delta):
	game_camera.position = lerp(game_camera.position, camera_move_to, delta*4)

func play_hit():
	hit_sfx.pitch_scale = 1 + randf_range(-.25, .25)
	hit_sfx.play()

func _calibrated():
	
	if Global.title_screen == true:
		title_screen.start_song()
		
		Global.skip_calibration = true
		title_screen = false
	else:
		song_manager._start_song()
