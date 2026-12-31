extends Node2D

const CAPY = preload("res://Capy/Capy.tscn")
const POINTS = [Vector2(-1,-1), Vector2.UP, Vector2(1,-1), Vector2.LEFT, Vector2.RIGHT, Vector2(-1,1), Vector2.DOWN, Vector2(1,1)]
var actors := []
var player
var stage := 0.0
var free_play := false
var pos := Vector2(480,375)

func _ready():
	for i in 8:
		var cell = i if i<4 else i+1
		var a = CAPY.instantiate()
		add_child(a)
		actors.append(a)
		a.scale = Vector2(2,2)
		a.position = Vector2(206 + 274*(cell%3), 208 + 216*floori(cell/3.0))
		a.face(POINTS[i])
	player = CAPY.instantiate()
	add_child(player)
	player.scale = Vector2(2,2)
	player.position = pos
	player.hide()

func _process(dt):
	stage = fmod(stage+dt, 6.0)
	var v = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	var shift = Input.is_key_pressed(KEY_SHIFT)
	if not v.is_zero_approx():
		free_play = true
	if Input.is_key_pressed(KEY_SPACE):
		free_play = false
	for i in 8:
		actors[i].visible = not free_play
		if not free_play:
			actors[i].set_motion(POINTS[i] if stage>=0.6 else Vector2.ZERO,stage>=3.6)
	player.visible = free_play
	if free_play:
		var old = pos
		pos = (pos + v.normalized() * (240.0 if shift else 64.0) * dt).clamp(Vector2(86,200), Vector2(874,634))
		player.position = pos.round()
		if dt>0:
			player.set_velocity((pos-old)/(2.0*dt),shift)
	queue_redraw()

func label_at(y: int, line: String, size: int, color: Color):
	draw_string(ThemeDB.fallback_font,Vector2(0,y),line,HORIZONTAL_ALIGNMENT_CENTER,960,size,color)

func _draw():
	draw_rect(Rect2(0,0,960,696),Color("d5e8ce"))
	for i in 212:
		var p = Vector2((i*373+15)%949,(i*i*37+13*i)%652)
		draw_rect(Rect2(p,Vector2(6,3)),Color("bddbb6"))
		draw_rect(Rect2(p+Vector2(6,-3),Vector2(3,3)),Color("bddbb6"))
	if not free_play:
		draw_rect(Rect2(378,281,204,119), Color("41715e"))
		draw_rect(Rect2(383,286,194,109), Color("ffedbc"),false,2)
		label_at(335,"CAPY",35,Color("ffedbc"))
		label_at(372,"Đứng" if stage<0.6 else ("Đi bộ" if stage<3.6 else "Chạy"),21,Color.WHITE)
	draw_rect(Rect2(0,656,960,40),Color("30584b"))
	label_at(683,"Mũi tên  ·  Di chuyển       Shift  ·  Chạy       Space  ·  Xem 8 hướng",18,Color("fff2ce"))
