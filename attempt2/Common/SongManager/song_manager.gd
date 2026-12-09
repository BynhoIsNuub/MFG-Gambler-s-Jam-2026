extends Node2D

const CHECKPOINTPARTICLE = preload("uid://dtao020kyew3w")
const NOTE_CLASS = preload("uid://pjb7c0bfug7t")

@export var play_beat = 0

@onready var conductor = $Conductor

@onready var ui = $UI
@onready var legendas_timer = $LegendasTimer
@onready var animation_player = $UI/AnimationPlayer
@onready var checkpoint_jingle = $CheckpointJingle

#SFX
@onready var whistle_sfx_1 = $SFX/WhistleSFX1
@onready var whistle_sfx_2 = $SFX/WhistleSFX2
@onready var hit_sfx = $SFX/HitSFX
@onready var score_text = $UI/ScoreText
@onready var scrolling_line = $UI/Control/ScrollingLine
@onready var legendas_label = $UI/LegendasLabel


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

@onready var number_text = $UI/NumberText
@onready var legendas_label_2 = $UI/LegendasLabel2

var g_delta = 0
var key_buffer : float = 0
var beat_buffer : float = 0
var down_beat_buffer : float = 0

var freestyle_beats = 0

var beat_pressed = false
var play_next_beat = "Noone"
var next_beat_to_hit = -1
var deactivate_spam = 0
var score = 0
var reactivate_ooops = 0

var z = "confirm_key"
var x = "return_key"
var c = "menu_key"

var has_jingled = false

var sprites = {
	"confirm_key" :"res://Assets/SongManager/z.png",
	"return_key" :"res://Assets/SongManager/x.png",
	"menu_key" :"res://Assets/SongManager/c.png"
}

var events = [
	
	[20*4, "EndFreestyle"],
	[7*4*4+3, "Number3"],
	[7*4*4+4, "Number2"],
	[7*4*4+5, "Number1"],
	[7*4*4+6, "Spam"],
	
	[144, "Checkpoint"],
	[43*4, "Checkpoint"],
	[49*4, "Checkpoint"],
	
	[60*4+1, "Number3"],
	[60*4+2, "Number2"],
	[60*4+3, "Number1"],
	[60*4+4, "Spam"],
	[62*4+8+7, "Yipee"]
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
	
	
	[2+42*4,"res://Soundtrack/DogLines/assusta.wav", x, "Scare the"],
	[2+42*4+1, "res://Soundtrack/DogLines/car.wav", c, "mail"],
	[2+42*4+2,"res://Soundtrack/DogLines/teiro.wav", x, "man!"],
	[2+43*4,"res://Soundtrack/DogLines/teiro.wav", x, "man!"],
	[2+45*4,  "res://Soundtrack/DogLines/persegue.wav", z, "Chase THE"],
	[2+45*4+1, "res://Soundtrack/DogLines/moto.wav", x, "bi-"],
	[2+45*4+2, "res://Soundtrack/DogLines/queiro.wav", c, "ker!"],
	[2+46*4, "res://Soundtrack/DogLines/queiro.wav", c, "ker!"],
	
	
	[52*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif1.wav", z, "bark ( when )"],
	[52*4+3,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif2.wav", z, "bark ( the )"],
	[53*4,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif3.wav", x, "bark ( world )"],
	[53*4+1,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif4.wav", c, "bark ( finally )"],
	[53*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif5.wav", x, "bark ( ends )"],
	[54*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif6.wav", z, "bark ( will )"],
	[54*4+3,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif7.wav", z, "bark ( have )"],
	[55*4,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif8.wav", x, "bark ( you )"],
	[55*4+1,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif9.wav", c, "bark ( ate )"],
	[55*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif10.wav", x, "bark ( the )"],
	[55*4+2+1.5,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif11.wav", x, "bark ( bone? )"],
	
	[56*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif1.wav", z, "bark ( when )"],
	[56*4+3,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif2.wav", z, "bark ( the )"],
	[57*4,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif3.wav", x, "bark ( world )"],
	[57*4+1,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif4.wav", c, "bark ( finally )"],
	[57*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif5.wav", x, "bark ( ends )"],
	[58*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif6.wav", z, "bark ( will )"],
	[58*4+3,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif7.wav", z, "bark ( have )"],
	[59*4,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif8.wav", x, "bark ( you )"],
	[59*4+1,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif9.wav", c, "bark ( ate )"],
	[59*4+2,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif10.wav", x, "bark ( the )"],
	[59*4+2+1.5,"res://Soundtrack/DogLines/MafiaMotif/mafiamotif11.wav", x, "bark ( bone? )"],
	]


var legendas = [
				[3*4,"So, Doggy, you wanna learn how to patrol?", 4],
				[8*4,"Then, we're gonna do it like this", 4],
				[10*4,"Scare the mailman!", 4],
				[14*4, "Chase the biker!", 4],
				[18*4, "With the brasilian style!", 4],
				[20*4,"It's 11 o'clock!", 4],
				[20*4+2,"And we have a lot to learn!", 4],
				[21*4+1,"We have to wake up that dude.", 4],
				[22*4+1,"His name's Ronaldo, a normal guy.", 4],
				[23*4+1,"He wakes at 6 to get the bus.", 4],
				[24*4+1,"And for that we will bark as loud as we can", 4],
				[25*4+1,"I will do a countdown and when it goes to 0", 5],
				[27*4+1,"Spam every single key on your keyboard", 4],
				[7*4*4+6+8+1, "DUDE, THESE ILL-FATED DOGS BARKING, LET ME SLEEP!", 8, "Guy"],
				[7*4*4+6+8+6+3, "IN A PLAIN SUNDAY", 8, "Guy"],
				[7*4*4+6+8+6+5, "*angry noises*", 8, "Guy"],
				[37*4, "Great job friend!", 4],
				[37*4+3, "When he goes to sleep. . .", 4],
				[38*4+2, "We'll do it again", 4],
				[39*4+2,"Scare the mailman!", 4],
				[40*4+2,"man!", 4],
				[40*4+3,"mail-", 4],
				[41*4,"man!", 4],
				
				[43*4+2,"Chase the biker!", 4],
				
				[47*4+2,"*dog shreding that guitar like crazy*", 8],
				
				[61*4+9, "sure.", .5, "Guy"],
				[61*4+8+5, "its gonna be like that.", 1, "Guy"],
				
				
				]

func _ready():
	Global.InputCrotchet.connect(input_beat)
	
	Global.InputDownBeat.connect(input_down_beat)
	Global.RealCrotchet.connect(real_beat)
	ui.hide()


func _process(delta):
	spam_text.visible = spam
	score_text.text = "[center]Score : " + str(score)
	registering_beats(delta)
	
	cursorscroll.scale = lerp(cursorscroll.scale, Vector2.ONE, delta*16)
	if started !=true:
		return
	
	scrolling_line.position.x -= 16/Global.crotchet*delta
	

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
		independent_area_code()
		if freestyle_beats > 0:
			Global.BeatHit.emit(key)
		
		
		key_buffer = 0
		beat_buffer = 0
		
		beat_pressed = true
		
		
		key = ""
		some_action_pressed = false
		
	
	
	if down_beat_buffer > 0 and key_buffer and key != "" and Global.input_beat_count > 0:
		independent_area_code()
		if freestyle_beats <= 0:
			Global.DownHit.emit(key)
		
		key_buffer = 0
		beat_buffer = 0
		
		key = ""
		some_action_pressed = false
		
		
		key = ""
		some_action_pressed = false
	
	
	#if beat_buffer == 0 and beat_pressed == false and has_punished == false  and next_beat_to_hit == Global.input_beat_count:
		#Global.BeatLost.emit()
		#has_punished = true
		#Global.anti_spam = false
		#score -= 2
		#Global.player_hp -= 1
		#key = ""
		#some_action_pressed = false
		#
	
	


func _start_song():
	if Global.checkpoint_beat == 0:
		conductor.play_from_beat(play_beat)
	else:
		conductor.play_from_beat(Global.checkpoint_beat)
	
	ui.show()
	scroll_texture.size.x = conductor.song_length/conductor.crotchet*16
	
	scrolling_line.position.x += Global.visual_latency*Global.crotchet
	
	started = true
	
	
	while legendas[0][0] < Global.input_beat_count:
		legendas.remove_at(0)
	
	while events[0][0] < Global.input_beat_count:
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
	

func miss():
	if  sing_dog.is_inside_tree():
		sing_dog.stop()
		sing_dog.stream = load("res://Soundtrack/DogLines/OOOPs.wav")
		sing_dog.play()
	
	score -= 2
	Global.player_hp -= 1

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


func real_beat():
	if started == false:
		return
	
	if freestyle_beats <=0:
		if has_jingled == false:
			has_jingled = true
			jingle.pitch_scale = 1 + randf_range(-.25, .25)
			jingle.play()
		
	if deactivate_spam == Global.input_beat_count:
		spam = false
	
	if freestyle_beats <= 0:
		reactivate_ooops = clamp(reactivate_ooops+1, 0, 6)
	else:
		reactivate_ooops = 0
		has_reset = false
	
	freestyle_beats = clamp(freestyle_beats-1, 0, 9999)
	
	if reactivate_ooops == 6 and has_reset == false:
		sing_keys = {
		"confirm_key" : "Noone",
		"return_key" : "Noone",
		"menu_key" : "Noone"
		}
		
		has_reset = true
	
	if play_next_beat != "Noone":
		match play_next_beat:
			"Whistle2":
				whistle_sfx_2.pitch_scale = 1 + randf_range(-.25, .25)
				whistle_sfx_2.play()
	
		
		play_next_beat = "Noone"
	if legendas.size() > 0:
		if Global.input_beat_count == legendas[0][0]:
			legendas_label.text = "[center]"+ legendas[0][1]
			legendas_label.visible = true
			
			legendas_timer.stop()
			legendas_timer.wait_time = legendas[0][2]
			legendas_timer.start()
			legendas.remove_at(0)
		
	if events.size() > 0:
		if Global.input_beat_count == events[0][0]:
			match events[0][1]:
				"Whistle":
					whistle_sfx_1.pitch_scale = 1 + randf_range(-.25, .25)
					whistle_sfx_1.play()
					
					play_next_beat = "Whistle2"
					
					next_beat_to_hit = events[0][0]+3
					
				"Number1":
					number_text.text = "[center]1"
					number_text.visible = true
				"Number2":
					number_text.text = "[center]2"
					number_text.visible = true
				"Number3":
					number_text.text = "[center]3"
					number_text.visible = true
					
				"Spam":
					spam = true
					deactivate_spam = events[0][0]+8
					number_text.visible = false
				"EndFreestyle":
					freestyle_beats = 0
				"Yipee":
					animation_player.play("yipee")
				"Checkpoint":
					
					var c = CHECKPOINTPARTICLE.instantiate()
					c.position = player.position
					c.position.y -= 32
					add_child(c)
					
					Global.checkpoint_beat = Global.input_beat_count
					checkpoint_jingle.pitch_scale = 1 + randf_range(-.25, .25)
					checkpoint_jingle.play()
			
			
			events.remove_at(0)	



func independent_area_code():
	
	if in_area == null:
		if sing_keys[key] == "Noone":
			miss()
			key_buffer = 0
			beat_buffer = 0
			
			
			some_action_pressed = false
			
			beat_pressed = false
			return
		
		
	
	
	
	if in_area != null:
		
		if key != in_area.key and in_area.pressed == false:
			miss()
			key_buffer = 0
			beat_buffer = 0
			
			some_action_pressed = false
			in_area.pressed = true
			in_area.modulate.a = .5
			beat_pressed = false
			return
		
		if in_area.pressed == true:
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
		
		in_area.modulate.a = .5
		in_area.pressed = true
		
		legendas_label_2.text = "[center]"+subtitle_keys[key]
		legendas_label_2.visible = true
		
		has_jingled = false
		freestyle_beats = 8
		reactivate_ooops = 0
		
	else:
		if freestyle_beats == 0:
			return
		
		if scratch != null:
			scratch.stop()
		
		
		scratch = scratches.pick_random()
		scratch.pitch_scale = 1 + randf_range(-.25, .25)
		scratch.play()
		
		legendas_label_2.text = "[center]"+subtitle_keys[key]
		legendas_label_2.visible = true
		
		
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
				
				Global.PlayerMove.emit()
				d.play()
			
func input_beat(d):
	if started == false:
		return
	
	
	beat_buffer = Global.beat_excuse*g_delta
	
	has_punished = false
	beat_pressed = false


func input_down_beat(down_number):
	down_beat_buffer = Global.beat_excuse*g_delta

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
