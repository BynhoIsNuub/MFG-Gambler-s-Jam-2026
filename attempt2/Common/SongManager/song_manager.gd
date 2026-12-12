extends Node2D

const CHECKPOINTPARTICLE = preload("uid://dtao020kyew3w")
const NOTE_CLASS = preload("uid://pjb7c0bfug7t")
const PATROL_SCREEN = preload("uid://ilks7hy148jk")

@export var play_beat = 0
@onready var caramelo = $Caramelo
@export var beaten_the_game = false

@onready var conductor = $Conductor
@onready var caramelo_sprite = $Caramelo/CarameloSprite
@onready var caramelo_timer = $CarameloTimer

@onready var ui = $UI
@onready var legendas_timer = $LegendasTimer
@onready var animation_player = $UI/AnimationPlayer
@onready var checkpoint_jingle = $CheckpointJingle
@onready var closing_window = $SFX/ClosingWindow

#SFX
@onready var whistle_sfx_1 = $SFX/WhistleSFX1
@onready var whistle_sfx_2 = $SFX/WhistleSFX2
@onready var hit_sfx = $SFX/HitSFX
@onready var score_text = $UI/ScoreText
@onready var scrolling_line = $UI/Control/ScrollingLine
@onready var legendas_label = $UI/LegendasLabel
@onready var background = $Background


var in_area = null
@onready var dog_sounds = [
	$SFX/DogSounds/DogSound1, 
	$SFX/DogSounds/DogSound2, 
	$SFX/DogSounds/DogSound3, 
	$SFX/DogSounds/DogSound4, 
	$SFX/DogSounds/DogSound5, 
	$SFX/DogSounds/DogSound6
]
@onready var scratches = [$Scratches/Scratch1, $Scratches/Scratch2, $Scratches/Scratch3, $Scratches/Scratch4, $Scratches/Scratch5, $Scratches/Scratch6, $Scratches/Scratch7]
@onready var jingle = $Jingle

@onready var spam_text : RichTextLabel = $UI/SpamTEXT
@onready var scroll_texture = $UI/Control/ScrollingLine/ScrollTexture
@onready var player = $Player
@onready var cursorscroll = $UI/Cursorscroll
@onready var main = get_parent()

var has_reset = false
var has_punished = false
var hpitch = 0
var key = ""
var some_action_pressed = false
var started = false
var spam = false
var scratch = null

@onready var sing_dog = $SingDog
var sing_keys = {
	"confirm_key" : "Noone",
	"return_key" : "Noone",
	"menu_key" : "Noone"
}

var subtitle_keys = {
	"confirm_key" : "Noone",
	"return_key" : "Noone",
	"menu_key" : "Noone"
}

@onready var window_timer = $WindowTimer
@onready var number_text = $UI/NumberText
@onready var legendas_label_2 = $UI/LegendasLabel2

var g_delta = 0
var key_buffer : float = 0
var beat_buffer : float = 0
var down_beat_buffer : float = 0

var freestyle_beats = 0
var safe_guard
@onready var tutorial_text = $UI/TutorialText

var beat_pressed = false
var play_next_beat = "Noone"
var next_beat_to_hit = -1
var deactivate_spam = 0
var score = 0

var z = "confirm_key"
var x = "return_key"
var c = "menu_key"

var has_played_a_key = false
var has_jingled = true

var sprites = {
	"confirm_key" :"res://Assets/SongManager/z.png",
	"return_key" :"res://Assets/SongManager/x.png",
	"menu_key" :"res://Assets/SongManager/c.png"
}
var readjustbonus = +8

var events = [
	[10*4-1, "Checkpoint"],
	
	[20*4, "EndFreestyle"],
	
	[7*4*4+3+readjustbonus, "Number3"],
	[7*4*4+4+readjustbonus, "Number2"],
	[7*4*4+5+readjustbonus, "Number1"],
	[7*4*4+6+readjustbonus, "Spam"],
	
	[144+8+readjustbonus, "Checkpoint"],
	[43*4+readjustbonus, "Checkpoint"],
	
	[47*4+2+readjustbonus, "DogGuitar"],
	
	[49*4+readjustbonus, "Checkpoint"],
	
	
	[60*4+1+readjustbonus, "Number3"],
	[60*4+2+readjustbonus, "Number2"],
	[60*4+3+readjustbonus, "Number1"],
	[60*4+4+readjustbonus, "Spam"],
	[62*4+8+7+readjustbonus, "Yipee"]
	]

var notes = [
	[28, "res://Soundtrack/DogLines/aham.wav", z, "uhum"],
	[13*4, "res://Soundtrack/DogLines/assusta.wav", z, "Scare the"],
	[13*4+1, "res://Soundtrack/DogLines/car.wav", z, "mail"],
	[13*4+2, "res://Soundtrack/DogLines/teiro.wav", x, "man!"],
	[16*4, "res://Soundtrack/DogLines/persegue.wav", z, "Chase THE"],
	[16*4+1, "res://Soundtrack/DogLines/moto.wav", x, "bi-"],
	[16*4+2, "res://Soundtrack/DogLines/queiro.wav", c, "ker"],
	[20*4, "res://Soundtrack/DogLines/comjeitinho.wav", z, "The brasilian"],
	[20*4+2, "res://Soundtrack/DogLines/brasileiro.wav", x, "style"],
	
	
	[2+42*4+readjustbonus,"res://Soundtrack/DogLines/assusta.wav", x, "Scare the"],
	[2+42*4+1+readjustbonus, "res://Soundtrack/DogLines/car.wav", c, "mail"],
	[2+42*4+2+readjustbonus,"res://Soundtrack/DogLines/teiro.wav", x, "man!"],
	[2+43*4+readjustbonus,"res://Soundtrack/DogLines/teiro.wav", x, "man!"],
	[2+45*4+readjustbonus,  "res://Soundtrack/DogLines/persegue.wav", z, "Chase THE"],
	[2+45*4+1+readjustbonus, "res://Soundtrack/DogLines/moto.wav", x, "bi-"],
	[2+45*4+2+readjustbonus, "res://Soundtrack/DogLines/queiro.wav", c, "ker!"],
	[2+46*4+readjustbonus, "res://Soundtrack/DogLines/queiro.wav", c, "ker!"],
	
	
	[52*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif1.wav", z, "bark ( when )"],
	[52*4+3+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif2.wav", z, "bark ( the )"],
	[53*4+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif3.wav", x, "bark ( world )"],
	[53*4+1+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif4.wav", c, "bark ( finally )"],
	[53*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif5.wav", x, "bark ( ends )"],
	[54*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif6.wav", z, "bark ( will )"],
	[54*4+3+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif7.wav", z, "bark ( have )"],
	[55*4+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif8.wav", x, "bark ( you )"],
	[55*4+1+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif9.wav", c, "bark ( ate )"],
	[55*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif10.wav", x, "bark ( the )"],
	[55*4+2+1.5+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif11.wav", x, "bark ( bone? )"],
	
	[56*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif1.wav", z, "bark ( when )"],
	[56*4+3+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif2.wav", z, "bark ( the )"],
	[57*4+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif3.wav", x, "bark ( world )"],
	[57*4+1+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif4.wav", c, "bark ( finally )"],
	[57*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif5.wav", x, "bark ( ends )"],
	[58*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif6.wav", z, "bark ( will )"],
	[58*4+3+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif7.wav", z, "bark ( have )"],
	[59*4+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif8.wav", x, "bark ( you )"],
	[59*4+1+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif9.wav", c, "bark ( ate )"],
	[59*4+2+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif10.wav", x, "bark ( the )"],
	[59*4+2+1.5+readjustbonus,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif11.wav", x, "bark ( bone? )"],
	]

var legendas = [
				[3*4,"So, Doggy. . .", 1],
				[3*4+4,"You wanna learn how to patrol?", 2],
				[8*4,"Then, we're gonna do it like this", 3],
				[10*4,"Scare the mailman!", 2],
				[14*4, "Chase the biker!", 1],
				[18*4, "With the brasilian style!", 2],
				[20*4,"It's 11 o'clock!", 4],
				[20*4+2,"And we have a lot to learn!", 4],
				[21*4+1,"We have to wake up that dude.", 4],
				[22*4+1,"His name's Ronaldo, a normal guy.", 4],
				[23*4, "Grab's my fur and give me a brutal petting.", 4],
				[23*4+1+4,"He wakes at 6 to get the bus.", 4],
				[24*4+2+4,"And for that we will bark as loud as we can", 4],
				[25*4+2+4,"I will do a countdown and when it goes to 0", 5],
				[27*4+1+4,"Spam every single key on your keyboard", 3],
				[7*4*4+6+8+1+readjustbonus, "DUDE, THESE ILL-FATED DOGS BARKING, LET ME SLEEP!", 8, "Guy"],
				[7*4*4+6+8+6+3+readjustbonus, "IN A PLAIN SUNDAY", 8, "Guy"],
				[7*4*4+6+8+6+6+readjustbonus, "*angry noises*", 8, "Guy"],
				
				
				[37*4+readjustbonus, "Great job friend!", 4],
				[37*4+3+readjustbonus, "When he goes to sleep. . .", 4],
				[38*4+2+readjustbonus, "We'll do it again", 1],
				[39*4+2+readjustbonus,"Scare the mailman!", 1],
				[40*4+readjustbonus,"man!", 1],
				[40*4+2+readjustbonus,"mail-", 1],
				[41*4-1+readjustbonus,"man!", 1],
				
				[43*4+2+readjustbonus,"Chase the biker!", 1],
				
				[47*4+2+readjustbonus,"*dog shreding that telecaster like crazy*", 20, "DogGuitar"],
				
				[61*4+9+readjustbonus, "sure.", .5, "Guy"],
				[61*4+8+5+readjustbonus, "its gonna be like that.", 1, "Guy"],
				
				
				]


## Functions

func _ready():
	Global.InputCrotchet.connect(input_beat)
	Global.VisualCrotchet.connect(visual_beat)
	
	Global.InputDownBeat.connect(input_down_beat)
	Global.RealCrotchet.connect(real_beat)
	ui.hide()
	
	

func _process(delta):
	
	if conductor.playing == false and beaten_the_game == true:
		if Input.is_action_just_pressed("confirm_key"):
			
			main.game_camera.position = main.default_camera_pos
			main.camera_move_to = main.default_camera_pos
			
			var v = PATROL_SCREEN.instantiate()
			get_parent().add_child(v)
			
			queue_free()
	
	if has_played_a_key == true and tutorial_text.visible == true:
		tutorial_text.hide()
	
	caramelo.scale = lerp(caramelo.scale, Vector2.ONE, delta*8)
	caramelo.skew = lerp(caramelo.skew, 0.0, delta*8)
	
	spam_text.visible = spam
	score_text.text = "[center]Score : " + str(score)
	registering_beats(delta)
	
	cursorscroll.scale = lerp(cursorscroll.scale, Vector2.ONE, delta*16)
	if started !=true:
		return
	
	scrolling_line.position.x -= 16/Global.crotchet*delta

func _start_song():
	
	
	if Global.checkpoint_beat == 0:
		conductor.play_from_beat(play_beat)
		
		var n = load("res://Common/Tutorial/tutorial_info_note.tscn").instantiate()
		n.position.x = 28*16 + Global.visual_latency*Global.crotchet
		n.position.y = 152.0
		
		scrolling_line.add_child(n)
	
	
		if has_played_a_key == false:
			tutorial_text.show()
		
	else:
		conductor.play_from_beat(Global.checkpoint_beat)
	
	ui.show()
	scroll_texture.size.x = conductor.song_length/conductor.crotchet*16
	
	scrolling_line.position.x += Global.visual_latency*Global.crotchet
	
	started = true
	
	
	while legendas[0][0] < Global.input_beat_count:
		legendas_code()
			
	while events[0][0] < Global.input_beat_count:
		if events[0][1] == "DogGuitar":
			caramelo_sprite.play("Guitar")
			
			
		
		events.remove_at(0)
	
	for i in notes:
		var n = NOTE_CLASS.instantiate()
		n.position.x = i[0]*16 + Global.visual_latency*Global.crotchet
		n.position.y = 152.0
		n.key = i[2]
		n.sample = i[1]
		n.legenda = i[3]
		
		scrolling_line.add_child(n)
		
	if Global.checkpoint_beat == 0:
		scrolling_line.position.x -= 16*play_beat
	else:
		scrolling_line.position.x -= 16*Global.checkpoint_beat



# Beats
func registering_beats(delta):
	key_buffer = clamp(key_buffer-delta, 0, 999)
	beat_buffer = clamp(beat_buffer-delta, 0, 999)
	down_beat_buffer = clamp(down_beat_buffer-delta, 0, 999)

	if started == false:
		return
	
	if spam == true:
		return
	
	
	if key_registering() != "":
		key = key_registering()
	
	g_delta = delta
	
	#print(key)
	
	if some_action_pressed == true:
		key_buffer = Global.beat_excuse*delta
	
	
	if beat_buffer > 0 and key_buffer > 0 and key != "" and Global.input_beat_count > 0:
		hit_code()
		
		if freestyle_beats > 0:
			Global.BeatHit.emit(key)
		
		
		key_buffer = 0
		beat_buffer = 0
		
		beat_pressed = true
		
		
		key = ""
		some_action_pressed = false
		
	
	
	if down_beat_buffer > 0 and key_buffer and key != "" and Global.input_beat_count > 0:
		
		hit_code()
		
		if freestyle_beats > 0:
			Global.DownHit.emit(key)
		
		key_buffer = 0
		beat_buffer = 0
		
		key = ""
		some_action_pressed = false
		
		
		key = ""
		some_action_pressed = false




func hit_code():
	
	if freestyle_beats == 0:
		safe_guard = true
		
		if has_jingled == false:
			
			jingle.pitch_scale = 1 + randf_range(-.25, .25)
			has_jingled = true
	
	if in_area == null: ## IF NOTE IS NOT IN AREA
		if sing_keys[key] == "Noone" and safe_guard == false:
			miss()
			key_buffer = 0
			beat_buffer = 0
			
			some_action_pressed = false
			
			beat_pressed = false
			return
		
		
		if safe_guard == true:
			sing_keys = {
			"confirm_key" : "Noone",
			"return_key" : "Noone",
			"menu_key" : "Noone"
			}
			return
		
		
		if scratch != null:
			scratch.stop()
		
		
		
		
		scratch = scratches.pick_random()
		scratch.pitch_scale = 1 + randf_range(-.25, .25)
		scratch.play()
		
		legendas_label_2.text = "[center]"+subtitle_keys[key]
		legendas_label_2.visible = true
		
		spawn_fake_note()
		
	else: ## IF IT IS
		if key != in_area.key and in_area.pressed == false: ## IF MISSED
			miss()
			key_buffer = 0
			beat_buffer = 0
			
			some_action_pressed = false
			in_area.pressed = true
			in_area.modulate.a = .5
			beat_pressed = false
			has_played_a_key = true
			return
		
		has_played_a_key = true
		freestyle_beats = 8
		
		if in_area.pressed == false: 
			sing_keys[key] = in_area.sample
			safe_guard = false
			
			has_jingled = false
		
		if sing_keys[key] != "Noone":
			in_area.modulate.a = .5
			in_area.pressed = true
			
			
			
			
			safe_guard = false
			legendas_label_2.text = "[center]"+subtitle_keys[key]
			legendas_label_2.visible = true
			
			has_jingled = false
			
		else:
			miss()
			key_buffer = 0
			beat_buffer = 0
			
			some_action_pressed = false
			
			beat_pressed = false
			return
	
	
	main.camera_move_to.x = 128.0
	main.camera_move_to.y = main.default_camera_pos.y
	
	score += 5
	if sing_keys[key] != "Noone":
		sing_dog.stop()
		sing_dog.stream = load(sing_keys[key])
		sing_dog.play()
	
	
	Global.PlayerMove.emit()

func _unhandled_input(event):
	if spam == true:
		if event is InputEventKey:
			if event.is_pressed() == true and event.is_echo() == false:
				var d = dog_sounds.pick_random()
				score += 2
				d.pitch_scale = 1 + randf_range(-.25, .25)
				hit_sfx.pitch_scale = hpitch + 1
				hit_sfx.play()
				hpitch += .025
				
				main.camera_move_to.x = 128.0
				main.camera_move_to.y = main.default_camera_pos.y
				
				Global.PlayerMove.emit()
				d.play()

func real_beat():
	if started == false:
		return
	
	if freestyle_beats == 0:
		if has_jingled == false:
			has_jingled = true
			jingle.pitch_scale = 1 + randf_range(-.25, .25)
			jingle.play()
		
	if deactivate_spam == Global.input_beat_count:
		spam = false
	
	#if freestyle_beats == 0:
		#sing_keys = {
		#"confirm_key" : "Noone",
		#"return_key" : "Noone",
		#"menu_key" : "Noone"
		#}
		#safe_guard = true
		#
	
	freestyle_beats = clamp(freestyle_beats-1, 0, 9999)
	
	
	
	event_code()

func input_beat(d):
	if started == false:
		return
	
	
	beat_buffer = Global.beat_excuse*g_delta
	
	has_punished = false
	beat_pressed = false

func input_down_beat(down_number):
	down_beat_buffer = Global.beat_excuse*g_delta

func visual_beat(d):
	if started == false:
		return
	
	match caramelo_sprite.animation:
		"default":
			caramelo.scale = Vector2(1.3, .7)
		"Sing":
			caramelo.scale = Vector2(1.1, .9)
		"Guitar":
				caramelo.scale = Vector2(1.3, .7)
				#var p = ["Skew", "Scale"].pick_random()
				#
				#match p:
					#"Skew":
						#caramelo.skew = deg_to_rad([-45, 45].pick_random())
					#"Scale":
						#
						#caramelo.scale = [Vector2(.5, 1.5), Vector2(1.5, .5)].pick_random()
				#
		#	caramelo.scale = Vector2(.8, 1.2)
	
	legendas_code()



func event_code():
	
	if events.size() > 0:
		if Global.input_beat_count == events[0][0]:
			match events[0][1]:
				"DogGuitar":
					caramelo_sprite.play("Guitar")
					
					
				"Number1":
					number_text.text = "[center]1"
					number_text.visible = true
					
					caramelo_sprite.play("Sing")
					caramelo.scale = Vector2(.4, 1.6)
					
					caramelo_timer.wait_time = .2
					caramelo_timer.start()
					main.camera_move_to.x = 192.0
					main.camera_move_to.y = main.default_camera_pos.y
				"Number2":
					number_text.text = "[center]2"
					number_text.visible = true
					
					caramelo_sprite.play("Sing")
					caramelo.scale = Vector2(.4, 1.6)
					
					caramelo_timer.wait_time = .2
					caramelo_timer.start()
					
					main.camera_move_to.x = 192.0
					main.camera_move_to.y = main.default_camera_pos.y
				"Number3":
					number_text.text = "[center]3"
					number_text.visible = true
					
					caramelo_sprite.play("Sing")
					caramelo.scale = Vector2(.4, 1.6)
					
					caramelo_timer.wait_time = .2
					caramelo_timer.start()
					main.camera_move_to.x = 192.0
					main.camera_move_to.y = main.default_camera_pos.y
					
				"Spam":
					spam = true
					deactivate_spam = events[0][0]+8
					number_text.visible = false
				"EndFreestyle":
					freestyle_beats = 0
				"Yipee":
					animation_player.play("yipee")
				"Checkpoint":
					print(Global.input_beat_count)
					var cs = CHECKPOINTPARTICLE.instantiate()
					cs.position = player.position
					cs.position.y -= 32
					add_child(cs)
					
					Global.checkpoint_beat = Global.input_beat_count
					checkpoint_jingle.pitch_scale = 1 + randf_range(-.25, .25)
					checkpoint_jingle.play()
			
			
			events.remove_at(0)	

func legendas_code():
	if legendas.size() > 0:
		
		if Global.input_beat_count >= legendas[0][0]:
			
			if legendas[0].size() == 4:
				if legendas[0][3] == "Guy":
					main.camera_move_to.x = 192.0
					main.camera_move_to.y = 26.0
					background.play("WindowOpen")
					window_timer.start()
				else:
					main.camera_move_to.x = 192.0
					main.camera_move_to.y = main.default_camera_pos.y
					
				
				
			else:
				main.camera_move_to.x = 192.0
				main.camera_move_to.y = main.default_camera_pos.y
				
				caramelo_sprite.play("Sing")
				caramelo.scale = Vector2(.4, 1.6)
	
			legendas_label.text = "[center]"+ legendas[0][1]
			legendas_label.visible = true
			
			legendas_timer.stop()
			legendas_timer.wait_time = legendas[0][2]+1
			legendas_timer.start()
			
			caramelo_timer.stop()
			caramelo_timer.wait_time = legendas[0][2]
			caramelo_timer.start()
			
			legendas.remove_at(0)


func spawn_fake_note():
	var ar = Area2D.new()
	var col = CollisionShape2D.new()
	var s = RectangleShape2D.new()
	
	var spr = Sprite2D.new()
	col.set_shape(s)
	col.shape.size = Vector2(16, 16)
	
	spr.texture = load(sprites[key])
	
	spr.modulate.a = .5
	
	ar.add_to_group("FakeNote")
	
	scrolling_line.add_child(ar)
	ar.global_position = Vector2(72, 152)
	ar.add_child(spr)
	ar.add_child(col)




func miss():
	if  sing_dog.is_inside_tree():
		sing_dog.stop()
		sing_dog.stream = load("res://Soundtrack/DogLines/OOOPs.wav")
		sing_dog.play()
	
	score -= 2
	Global.player_hp -= 1

func key_registering():
	if Input.is_action_just_pressed("confirm_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		
		cursorscroll.scale = Vector2(.5, .5)
		return "confirm_key"
	
	if Input.is_action_just_pressed("return_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		cursorscroll.scale = Vector2(.5, .5)
		return "return_key"
		
	if Input.is_action_just_pressed("menu_key"):
		some_action_pressed = true
		Global.PressedAKey.emit()
		
		cursorscroll.scale = Vector2(.5, .5)
		return "menu_key"
		
	#if Input.is_action_just_pressed("left_key"):
		#some_action_pressed = true
		#Global.PressedAKey.emit()
		#
		#return "left_key"
	#
	#if Input.is_action_just_pressed("right_key"):
		#some_action_pressed = true
		#Global.PressedAKey.emit()
		#
		#return "right_key"
	
	return ""




func _on_detect_area_area_entered(area):
	if area.is_in_group("Note"):
		in_area = area
		sing_keys[area.key] = area.sample
		subtitle_keys[area.key] = area.legenda

func _on_detect_area_area_exited(area):
	if area.is_in_group("Note") and area.pressed == false:
		miss()
	
	if in_area == area:
		in_area = null




func _on_color_area_area_entered(area):
	if area.is_in_group("Note"):
		area.modulate.a = .5

func _on_subtitles_timer_timeout():
	legendas_label.visible = false
	
func _on_kill_area_area_entered(area):
	if area.is_in_group("Note"):
		area.queue_free()
	if area.is_in_group("FakeNote"):
		area.queue_free()

func _on_sing_dog_finished():
	legendas_label_2.visible = false

func _on_window_timer_timeout():
	background.play("Normal")
	closing_window.play()

func _on_caramelo_timer_timeout():
	caramelo_sprite.play("default")


func _on_conductor_song_ended() -> void:
	beaten_the_game = true
