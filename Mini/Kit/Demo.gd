extends Node2D

const SCENES = [preload("res://MiniCapy/CapyC2.tscn"), preload("res://MiniCapy/CapyMocKhoa.tscn")]
const DIRECTIONS = [Vector2.DOWN, Vector2(1,1), Vector2.RIGHT, Vector2(1,-1), Vector2.UP, Vector2(-1,-1), Vector2.LEFT, Vector2(-1,1)]
var actors := []
var elapsed := 0.0
var manual := false
var center := Vector2(480,350)

func _ready():
	for scene in SCENES:
		var a = scene.instantiate()
		add_child(a)
		actors.append(a)
		a.scale = Vector2(3,3)
	_place()

func _place():
	for i in 2:
		actors[i].position = center.round() + Vector2(300*i-150,0)

func _process(dt):
	var v := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if not v.is_zero_approx():
		manual = true
	if Input.is_key_pressed(KEY_SPACE):
		manual = false
		elapsed = 0
		center = Vector2(480,350)
	if manual:
		var prev := center
		var fast := Input.is_key_pressed(KEY_SHIFT)
		center = (center + v.normalized() * (300 if fast else 84)*dt).clamp(Vector2(276,290),Vector2(684,470))
		for a in actors:
			a.set_velocity((center-prev)/maxf(dt,0.00001),fast)
	else:
		elapsed = fmod(elapsed+dt,20.0)
		var aim = DIRECTIONS[int(elapsed/2.5)]
		var t := fmod(elapsed,2.5)
		for a in actors:
			if t<0.3:
				a.face(aim)
			else:
				a.set_motion(aim,t>=1.3)
	_place()

func _draw():
	draw_rect(Rect2(0,0,960,540),Color("f7f5ec"))
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(0,514),"Mũi tên để đi   ·   Giữ Shift để chạy   ·   Space để xem 8 hướng",HORIZONTAL_ALIGNMENT_CENTER,960,20,Color("64351f"))
