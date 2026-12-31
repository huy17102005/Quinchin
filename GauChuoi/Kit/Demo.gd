extends Node2D
const ACTOR = preload("res://GauChuoi/GauChuoi.tscn")
const V = [Vector2.DOWN,Vector2(1,1),Vector2.RIGHT,Vector2(1,-1),Vector2.UP,Vector2(-1,-1),Vector2.LEFT,Vector2(-1,1)]
var actors := []
var elapsed := 0.0
var manual := false
var pos := Vector2(480,410)

func _ready():
	for i in 3:
		var a = ACTOR.instantiate()
		add_child(a)
		a.scale *= 3.0
		actors.append(a)
	_place()

func _place():
	for i in 3:
		actors[i].visible = not manual or i==1
		actors[i].position = pos.round()+Vector2((i-1)*300,0)

func _process(dt):
	var v := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if not v.is_zero_approx():
		manual=true
	if Input.is_key_pressed(KEY_SPACE):
		manual=false
		pos=Vector2(480,410)
		elapsed=0.0
	if manual:
		var prev := pos
		var fast := Input.is_key_pressed(KEY_SHIFT)
		pos=(pos+v.normalized()*(120 if fast else 32) * actors[1].scale.x*dt).clamp(Vector2(154,338),Vector2(806,468))
		for a in actors:
			a.set_velocity((pos-prev)/maxf(dt,0.00001),fast)
	else:
		elapsed=fmod(elapsed+dt,32.0)
		var t := fmod(elapsed,4.0)
		for i in 3:
			var aim = V[(int(elapsed/4.0)+2*i)%8]
			if t<1.5:
				actors[i].face(aim)
			else:
				actors[i].set_motion(aim,t>=2.5)
	_place()

func _draw():
	draw_rect(Rect2(0,0,960,540),Color("f7f5ec"))
	draw_string(ThemeDB.fallback_font,Vector2(0,514),"Mũi tên để lướt   ·   Giữ Shift để bay nhanh   ·   Space để xem 8 hướng",HORIZONTAL_ALIGNMENT_CENTER,960,20,Color("64351f"))
