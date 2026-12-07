extends Node2D

@onready var enemy = $Enemy
@onready var conductor = $Conductor

@onready var ui = $UI
@onready var player_head = $UI/Box/PlayerSide/PlayerHead
var beat_count_before_reset = 0
var started = false


@export var scroll_speed = 8
var head_original_pos =Vector2(-1.0, -6)
func _ready():
	Global.VisualCrotchet.connect(_beat)
	player_head.position = head_original_pos
	ui.hide()

func _process(delta):
	if started == false:
		return
	
	enemy.scale = lerp(enemy.scale, Vector2.ONE, delta*8)
	player_head.scale = lerp(player_head.scale, Vector2.ONE, delta*8)
	
	player_head.position += (delta*Global.crotchet*scroll_speed*12* Vector2(1, 0))
	

func _start_song():
	started = true
	beat_count_before_reset -= 1
	ui.show()
	conductor.play_from_beat()

func _beat(beat_n):
	if started == true:
		beat_count_before_reset += 1
	
	if beat_count_before_reset == 12:
		player_head.position = head_original_pos
		beat_count_before_reset = 0
	enemy.scale = Vector2(1.3, .7)
	player_head.scale = Vector2(1.3, .7)
