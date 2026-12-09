extends Area2D

@export var sample : AudioStream

@export var key : String = "confirm_key"
@onready var sprite = $Sprite

func _ready():
	key = ["confirm_key", "return_key", "menu_key"].pick_random()
	
	match key:
		"confirm_key":
			sprite.texture = load("res://Assets/SongManager/z.png")
		"return_key":
			sprite.texture = load("res://Assets/SongManager/x.png")
		"menu_key":
			sprite.texture = load("res://Assets/SongManager/c.png")
